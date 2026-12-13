package main

import (
	"net/http"
	"testing"
)

func TestParseTraceLoc(t *testing.T) {
	trace := "fl=114f1\nh=chatgpt.com\nip=1.2.3.4\nloc=jp\ntls=TLSv1.3\n"
	if got := parseTraceLoc(trace); got != "JP" {
		t.Fatalf("expected JP, got %q", got)
	}
	if got := parseTraceLoc("no loc field"); got != "" {
		t.Fatalf("expected empty, got %q", got)
	}
}

func TestClassifyChatGPTStatus(t *testing.T) {
	if r := classifyChatGPTStatus(http.StatusUnauthorized, `{"detail":"Missing token"}`, "", "SG"); r.Status != "unlocked" || r.Region != "SG" {
		t.Fatalf("unexpected ChatGPT unlocked result: %+v", r)
	}
	if r := classifyChatGPTStatus(http.StatusOK, "", "", "HK"); r.Status != "blocked" {
		t.Fatalf("expected HK to be blocked, got %+v", r)
	}
	if r := classifyChatGPTStatus(http.StatusForbidden, `unsupported_country`, "", "US"); r.Status != "blocked" {
		t.Fatalf("expected unsupported_country blocked, got %+v", r)
	}
	if r := classifyChatGPTStatus(http.StatusForbidden, "", "challenge", "US"); r.Status != "partial" {
		t.Fatalf("expected CF challenge partial, got %+v", r)
	}
}

func TestClassifyClaudeStatus(t *testing.T) {
	if r := classifyClaudeStatus(http.StatusOK, "https://claude.ai/login", "<html/>", "", "US"); r.Status != "unlocked" {
		t.Fatalf("expected Claude unlocked, got %+v", r)
	}
	if r := classifyClaudeStatus(http.StatusOK, "https://claude.ai/unavailable", "", "", "US"); r.Status != "blocked" {
		t.Fatalf("expected /unavailable blocked, got %+v", r)
	}
	if r := classifyClaudeStatus(http.StatusOK, "https://claude.ai/login", "", "", "CN"); r.Status != "blocked" {
		t.Fatalf("expected CN blocked, got %+v", r)
	}
}

func TestClassifyNetflixStatus(t *testing.T) {
	if r := classifyNetflixStatus(http.StatusOK, "https://www.netflix.com/jp/title/81280792", "", 0); r.Status != "unlocked" || r.Region != "JP" {
		t.Fatalf("expected Netflix JP full unlock, got %+v", r)
	}
	if r := classifyNetflixStatus(http.StatusNotFound, "https://www.netflix.com/title/81280792", "", http.StatusOK); r.Status != "partial" || r.Detail != "Originals Only" {
		t.Fatalf("expected Originals Only, got %+v", r)
	}
	if r := classifyNetflixStatus(http.StatusForbidden, "https://www.netflix.com/title/81280792", "", http.StatusForbidden); r.Status != "blocked" {
		t.Fatalf("expected blocked, got %+v", r)
	}
}

func TestClassifyYouTubeAndDisney(t *testing.T) {
	ytOK := classifyYouTubeBody(http.StatusOK, `...{"gl":"TW"}...`)
	if ytOK.Status != "unlocked" || ytOK.Region != "TW" {
		t.Fatalf("expected YouTube TW unlocked, got %+v", ytOK)
	}
	ytNo := classifyYouTubeBody(http.StatusOK, `YouTube Premium is not available in your country`)
	if ytNo.Status != "blocked" {
		t.Fatalf("expected YouTube blocked, got %+v", ytNo)
	}

	dpOK := classifyDisneyResponse(http.StatusOK, "https://www.disneyplus.com/en-sg", "<html/>")
	if dpOK.Status != "unlocked" || dpOK.Region != "SG" {
		t.Fatalf("expected Disney+ SG unlocked, got %+v", dpOK)
	}
	dpNo := classifyDisneyResponse(http.StatusForbidden, "https://www.disneyplus.com/unavailable", "")
	if dpNo.Status != "blocked" {
		t.Fatalf("expected Disney+ blocked, got %+v", dpNo)
	}
}
