fn main() {
    let token = std::env::var("TOKEN").unwrap_or_default();
    let profile = std::env::var("PROFILE").unwrap_or_default();
    if profile == "release" && token.is_empty() {
        panic!("TOKEN environment variable must be non-empty in release builds");
    }
    println!("cargo:rustc-env=TOKEN={}", token);
    println!("cargo:rerun-if-env-changed=TOKEN");
}
