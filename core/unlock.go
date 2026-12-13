package main

import (
	"context"
	"crypto/tls"
	"encoding/json"
	"io"
	"net"
	"net/http"
	"net/url"
	"regexp"
	"runtime"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

const unlockProbeTimeout = 6 * time.Second
const unlockMaxBodyBytes = 128 * 1024

var (
	probeUserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
	ytGLRegexp     = regexp.MustCompile(`"gl"\s*:\s*"([A-Z]{2})"`)
	nfLocaleRegexp = regexp.MustCompile(`^/([a-z]{2})(?:-[a-z]{2})?/title/`)
	dpLocaleRegexp = regexp.MustCompile(`^/[a-z]{2}-([a-z]{2})(?:/|$)`)
)

type UnlockServiceResult struct {
	Key       string `json:"key"`
	Name      string `json:"name"`
	Status    string `json:"status"`
	Region    string `json:"region,omitempty"`
	Detail    string `json:"detail,omitempty"`
	LatencyMs int64  `json:"latencyMs,omitempty"`
}

type NodeUnlockReport struct {
	ProxyName string                `json:"proxyName"`
	CheckedAt int64                 `json:"checkedAt"`
	Error     string                `json:"error,omitempty"`
	Services  []UnlockServiceResult `json:"services"`
}

func handleProbeNodeUnlock(proxyName string, fn func(string)) {
	go func() {
		defer func() {
			if r := recover(); r != nil {
				buf := make([]byte, 4096)
				n := runtime.Stack(buf, false)
				logError("panic in unlock probe: %v\n%s", r, buf[:n])
				raw, _ := json.Marshal(NodeUnlockReport{
					ProxyName: proxyName,
					CheckedAt: time.Now().UnixMilli(),
					Error:     "unlock probe panic",
					Services:  []UnlockServiceResult{},
				})
				fn(string(raw))
			}
		}()

		report := runNodeUnlockProbe(proxyName)
		raw, err := json.Marshal(report)
		if err != nil {
			logError("Error marshaling unlock report: %s", err)
			fn(`{"error":"marshal error","services":[]}`)
			return
		}
		fn(string(raw))
	}()
}

func runNodeUnlockProbe(proxyName string) NodeUnlockReport {
	proxies := tunnel.AllProxies()
	resolvedName := strings.TrimSpace(proxyName)
	proxy := proxies[resolvedName]
	if proxy == nil && resolvedName == "" {
		for _, fallback := range []string{"Proxy", "GLOBAL"} {
			if candidate := proxies[fallback]; candidate != nil {
				resolvedName = fallback
				proxy = candidate
				break
			}
		}
	}
	if proxy == nil {
		return NodeUnlockReport{
			ProxyName: resolvedName,
			CheckedAt: time.Now().UnixMilli(),
			Error:     "proxy not found",
			Services:  []UnlockServiceResult{},
		}
	}

	tlsConfig := &tls.Config{}
	if caCfg, err := ca.GetTLSConfig(ca.Option{}); err == nil && caCfg != nil && caCfg.RootCAs != nil {
		tlsConfig.RootCAs = caCfg.RootCAs
	}

	type probeDef struct {
		fn func(constant.Proxy, *tls.Config) UnlockServiceResult
	}
	probes := []probeDef{
		{probeChatGPT},
		{probeClaude},
		{probeNetflix},
		{probeYouTube},
		{probeDisneyPlus},
	}

	results := make([]UnlockServiceResult, len(probes))
	var wg sync.WaitGroup
	for i, p := range probes {
		wg.Add(1)
		go func(idx int, run func(constant.Proxy, *tls.Config) UnlockServiceResult) {
			defer wg.Done()
			results[idx] = run(proxy, tlsConfig)
		}(i, p.fn)
	}
	wg.Wait()

	return NodeUnlockReport{
		ProxyName: resolvedName,
		CheckedAt: time.Now().UnixMilli(),
		Services:  results,
	}
}

func newProxyProbeClient(proxy constant.Proxy, tlsConfig *tls.Config) *http.Client {
	transport := &http.Transport{
		DisableKeepAlives:     true,
		TLSHandshakeTimeout:   5 * time.Second,
		ResponseHeaderTimeout: unlockProbeTimeout,
		TLSClientConfig:       tlsConfig,
		DialContext: func(dialCtx context.Context, _ string, addr string) (net.Conn, error) {
			meta := constant.Metadata{
				NetWork: constant.TCP,
			}
			if err := meta.SetRemoteAddress(addr); err != nil {
				return nil, err
			}
			return proxy.DialContext(dialCtx, &meta)
		},
	}
	return &http.Client{
		Transport: transport,
		Timeout:   unlockProbeTimeout,
	}
}

type probeResponse struct {
	StatusCode  int
	FinalURL    string
	Headers     http.Header
	Body        string
	ElapsedMs   int64
	Err         error
}

func fetchProbeURL(proxy constant.Proxy, tlsConfig *tls.Config, targetURL string) probeResponse {
	start := time.Now()
	client := newProxyProbeClient(proxy, tlsConfig)
	ctx, cancel := context.WithTimeout(context.Background(), unlockProbeTimeout)
	defer cancel()

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, targetURL, nil)
	if err != nil {
		return probeResponse{Err: err, ElapsedMs: time.Since(start).Milliseconds()}
	}
	req.Header.Set("User-Agent", probeUserAgent)
	req.Header.Set("Accept-Language", "en-US,en;q=0.9")

	resp, err := client.Do(req)
	elapsed := time.Since(start).Milliseconds()
	if err != nil {
		return probeResponse{Err: err, ElapsedMs: elapsed}
	}
	defer func() {
		_ = resp.Body.Close()
	}()

	bodyBytes, _ := io.ReadAll(io.LimitReader(resp.Body, unlockMaxBodyBytes))
	finalURL := targetURL
	if resp.Request != nil && resp.Request.URL != nil {
		finalURL = resp.Request.URL.String()
	}
	return probeResponse{
		StatusCode: resp.StatusCode,
		FinalURL:   finalURL,
		Headers:    resp.Header,
		Body:       string(bodyBytes),
		ElapsedMs:  elapsed,
	}
}

func parseTraceLoc(body string) string {
	for _, line := range strings.Split(body, "\n") {
		line = strings.TrimSpace(line)
		if strings.HasPrefix(line, "loc=") {
			return strings.ToUpper(strings.TrimPrefix(line, "loc="))
		}
	}
	return ""
}

func isAIBlockedCountry(loc string) bool {
	switch strings.ToUpper(strings.TrimSpace(loc)) {
	case "CN", "HK", "MO", "RU", "BY", "IR", "KP", "CU", "SY", "VE", "AF":
		return true
	default:
		return false
	}
}

func probeChatGPT(proxy constant.Proxy, tlsConfig *tls.Config) UnlockServiceResult {
	trace := fetchProbeURL(proxy, tlsConfig, "https://chatgpt.com/cdn-cgi/trace")
	if trace.Err != nil {
		return UnlockServiceResult{
			Key:       "chatgpt",
			Name:      "ChatGPT",
			Status:    "error",
			Detail:    trace.Err.Error(),
			LatencyMs: trace.ElapsedMs,
		}
	}
	loc := parseTraceLoc(trace.Body)
	if isAIBlockedCountry(loc) {
		return UnlockServiceResult{
			Key:       "chatgpt",
			Name:      "ChatGPT",
			Status:    "blocked",
			Region:    loc,
			Detail:    "Region unsupported",
			LatencyMs: trace.ElapsedMs,
		}
	}

	api := fetchProbeURL(proxy, tlsConfig, "https://ios.chat.openai.com/public-api/mobile/server_status/v1")
	if api.Err != nil {
		return UnlockServiceResult{
			Key:       "chatgpt",
			Name:      "ChatGPT",
			Status:    "error",
			Region:    loc,
			Detail:    api.Err.Error(),
			LatencyMs: api.ElapsedMs,
		}
	}
	cf := api.Headers.Get("cf-mitigated")
	res := classifyChatGPTStatus(api.StatusCode, api.Body, cf, loc)
	res.LatencyMs = api.ElapsedMs
	return res
}

func classifyChatGPTStatus(statusCode int, body, cfMitigated, loc string) UnlockServiceResult {
	lower := strings.ToLower(body)
	if strings.Contains(lower, "unsupported_country") || isAIBlockedCountry(loc) {
		return UnlockServiceResult{
			Key:    "chatgpt",
			Name:   "ChatGPT",
			Status: "blocked",
			Region: loc,
			Detail: "Region unsupported",
		}
	}
	if statusCode == http.StatusOK || statusCode == http.StatusUnauthorized || statusCode == http.StatusNotFound {
		return UnlockServiceResult{
			Key:    "chatgpt",
			Name:   "ChatGPT",
			Status: "unlocked",
			Region: loc,
			Detail: "Web & API",
		}
	}
	if cfMitigated != "" && loc != "" {
		return UnlockServiceResult{
			Key:    "chatgpt",
			Name:   "ChatGPT",
			Status: "partial",
			Region: loc,
			Detail: "Region OK (CF challenge)",
		}
	}
	return UnlockServiceResult{
		Key:    "chatgpt",
		Name:   "ChatGPT",
		Status: "blocked",
		Region: loc,
		Detail: http.StatusText(statusCode),
	}
}

func probeClaude(proxy constant.Proxy, tlsConfig *tls.Config) UnlockServiceResult {
	trace := fetchProbeURL(proxy, tlsConfig, "https://claude.ai/cdn-cgi/trace")
	if trace.Err != nil {
		return UnlockServiceResult{
			Key:       "claude",
			Name:      "Claude",
			Status:    "error",
			Detail:    trace.Err.Error(),
			LatencyMs: trace.ElapsedMs,
		}
	}
	loc := parseTraceLoc(trace.Body)
	if isAIBlockedCountry(loc) {
		return UnlockServiceResult{
			Key:       "claude",
			Name:      "Claude",
			Status:    "blocked",
			Region:    loc,
			Detail:    "Region unsupported",
			LatencyMs: trace.ElapsedMs,
		}
	}

	login := fetchProbeURL(proxy, tlsConfig, "https://claude.ai/login")
	if login.Err != nil {
		return UnlockServiceResult{
			Key:       "claude",
			Name:      "Claude",
			Status:    "error",
			Region:    loc,
			Detail:    login.Err.Error(),
			LatencyMs: login.ElapsedMs,
		}
	}
	cf := login.Headers.Get("cf-mitigated")
	res := classifyClaudeStatus(login.StatusCode, login.FinalURL, login.Body, cf, loc)
	res.LatencyMs = login.ElapsedMs
	return res
}

func classifyClaudeStatus(statusCode int, finalURL, body, cfMitigated, loc string) UnlockServiceResult {
	lowerURL := strings.ToLower(finalURL)
	lowerBody := strings.ToLower(body)
	if strings.Contains(lowerURL, "/unavailable") ||
		strings.Contains(lowerBody, "app unavailable") ||
		isAIBlockedCountry(loc) {
		return UnlockServiceResult{
			Key:    "claude",
			Name:   "Claude",
			Status: "blocked",
			Region: loc,
			Detail: "Region unsupported",
		}
	}
	if statusCode == http.StatusOK {
		return UnlockServiceResult{
			Key:    "claude",
			Name:   "Claude",
			Status: "unlocked",
			Region: loc,
			Detail: "Available",
		}
	}
	if cfMitigated != "" && loc != "" {
		return UnlockServiceResult{
			Key:    "claude",
			Name:   "Claude",
			Status: "partial",
			Region: loc,
			Detail: "Region OK (CF challenge)",
		}
	}
	return UnlockServiceResult{
		Key:    "claude",
		Name:   "Claude",
		Status: "blocked",
		Region: loc,
		Detail: http.StatusText(statusCode),
	}
}

func probeNetflix(proxy constant.Proxy, tlsConfig *tls.Config) UnlockServiceResult {
	full := fetchProbeURL(proxy, tlsConfig, "https://www.netflix.com/title/81280792")
	if full.Err != nil {
		return UnlockServiceResult{
			Key:       "netflix",
			Name:      "Netflix",
			Status:    "error",
			Detail:    full.Err.Error(),
			LatencyMs: full.ElapsedMs,
		}
	}
	originURL := full.Headers.Get("x-originating-url")
	if full.StatusCode == http.StatusOK {
		res := classifyNetflixStatus(full.StatusCode, full.FinalURL, originURL, 0)
		res.LatencyMs = full.ElapsedMs
		return res
	}

	originals := fetchProbeURL(proxy, tlsConfig, "https://www.netflix.com/title/80018499")
	if originals.Err != nil {
		return UnlockServiceResult{
			Key:       "netflix",
			Name:      "Netflix",
			Status:    "blocked",
			Detail:    originals.Err.Error(),
			LatencyMs: full.ElapsedMs,
		}
	}
	res := classifyNetflixStatus(full.StatusCode, full.FinalURL, originURL, originals.StatusCode)
	res.LatencyMs = originals.ElapsedMs
	return res
}

func extractNetflixCountry(urls ...string) string {
	for _, raw := range urls {
		u, err := url.Parse(strings.TrimSpace(raw))
		if err != nil {
			continue
		}
		if matches := nfLocaleRegexp.FindStringSubmatch(strings.ToLower(u.Path)); len(matches) == 2 {
			return strings.ToUpper(matches[1])
		}
	}
	return ""
}

func classifyNetflixStatus(fullStatus int, fullFinalURL, originatingURL string, originalsStatus int) UnlockServiceResult {
	region := extractNetflixCountry(originatingURL, fullFinalURL)
	if fullStatus == http.StatusOK {
		if region == "" {
			region = "US"
		}
		return UnlockServiceResult{
			Key:    "netflix",
			Name:   "Netflix",
			Status: "unlocked",
			Region: region,
			Detail: "Full Library",
		}
	}
	if originalsStatus == http.StatusOK {
		return UnlockServiceResult{
			Key:    "netflix",
			Name:   "Netflix",
			Status: "partial",
			Region: region,
			Detail: "Originals Only",
		}
	}
	return UnlockServiceResult{
		Key:    "netflix",
		Name:   "Netflix",
		Status: "blocked",
		Detail: "Unavailable",
	}
}

func probeYouTube(proxy constant.Proxy, tlsConfig *tls.Config) UnlockServiceResult {
	resp := fetchProbeURL(proxy, tlsConfig, "https://www.youtube.com/premium")
	if resp.Err != nil {
		return UnlockServiceResult{
			Key:       "youtube",
			Name:      "YouTube",
			Status:    "error",
			Detail:    resp.Err.Error(),
			LatencyMs: resp.ElapsedMs,
		}
	}
	res := classifyYouTubeBody(resp.StatusCode, resp.Body)
	res.LatencyMs = resp.ElapsedMs
	return res
}

func classifyYouTubeBody(statusCode int, body string) UnlockServiceResult {
	lower := strings.ToLower(body)
	var region string
	if m := ytGLRegexp.FindStringSubmatch(body); len(m) == 2 {
		region = m[1]
	}
	if strings.Contains(lower, "youtube premium is not available in your country") ||
		strings.Contains(lower, "premium is not available in your country") {
		return UnlockServiceResult{
			Key:    "youtube",
			Name:   "YouTube",
			Status: "blocked",
			Region: region,
			Detail: "Premium unsupported",
		}
	}
	if statusCode == http.StatusOK {
		detail := "Premium Available"
		if region == "" {
			detail = "Reachable"
		}
		return UnlockServiceResult{
			Key:    "youtube",
			Name:   "YouTube",
			Status: "unlocked",
			Region: region,
			Detail: detail,
		}
	}
	return UnlockServiceResult{
		Key:    "youtube",
		Name:   "YouTube",
		Status: "blocked",
		Region: region,
		Detail: http.StatusText(statusCode),
	}
}

func probeDisneyPlus(proxy constant.Proxy, tlsConfig *tls.Config) UnlockServiceResult {
	resp := fetchProbeURL(proxy, tlsConfig, "https://www.disneyplus.com/")
	if resp.Err != nil {
		return UnlockServiceResult{
			Key:       "disney",
			Name:      "Disney+",
			Status:    "error",
			Detail:    resp.Err.Error(),
			LatencyMs: resp.ElapsedMs,
		}
	}
	res := classifyDisneyResponse(resp.StatusCode, resp.FinalURL, resp.Body)
	res.LatencyMs = resp.ElapsedMs
	return res
}

func classifyDisneyResponse(statusCode int, finalURL, body string) UnlockServiceResult {
	lowerURL := strings.ToLower(finalURL)
	lowerBody := strings.ToLower(body)
	var region string
	if u, err := url.Parse(finalURL); err == nil {
		if m := dpLocaleRegexp.FindStringSubmatch(strings.ToLower(u.Path)); len(m) == 2 {
			region = strings.ToUpper(m[1])
		}
	}
	if statusCode == http.StatusForbidden ||
		strings.Contains(lowerURL, "unavailable") ||
		strings.Contains(lowerBody, "disney+ is not available") ||
		strings.Contains(lowerBody, "sorry, disney+") {
		return UnlockServiceResult{
			Key:    "disney",
			Name:   "Disney+",
			Status: "blocked",
			Region: region,
			Detail: "Region unsupported",
		}
	}
	if statusCode >= http.StatusOK && statusCode < http.StatusBadRequest {
		return UnlockServiceResult{
			Key:    "disney",
			Name:   "Disney+",
			Status: "unlocked",
			Region: region,
			Detail: "Available",
		}
	}
	return UnlockServiceResult{
		Key:    "disney",
		Name:   "Disney+",
		Status: "blocked",
		Region: region,
		Detail: http.StatusText(statusCode),
	}
}
