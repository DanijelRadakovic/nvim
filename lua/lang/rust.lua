-- Rust is handled by rustaceanvim (lua/plugins/init.lua), which starts rust-analyzer itself. No native server is
-- declared here on purpose: two clients for one buffer would double every diagnostic and completion.
-- Install the server with: rustup component add rust-analyzer rust-src
return {}
