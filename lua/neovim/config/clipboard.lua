-- Let neovim use the default clipboard of the os
vim.opt.clipboard:append("unnamedplus")

-- Function to execute shell commands and capture their output
local function execute_command(command)
  local handle = io.popen(command)
  if not handle then
    return nil, "Failed to execute command"
  end
  local result = handle:read("*a")
  local success, reason = handle:close()
  if not success then
    return nil, "Failed to close command handle: " .. tostring(reason)
  end
  return result
end

-- Get the output of `uname -r` to determine the current OS
local uname_output = execute_command("uname -r")

-- Determine if running on WSL based on uname output
local is_wsl = uname_output and uname_output:lower():find("microsoft") ~= nil

-- Get the value of $DISPLAY to check if running under an RDP session (e.g., :13.0)
local display_output = os.getenv("DISPLAY")

-- Determine if RDP is active (based on $DISPLAY being :13.0)
local is_windows_terminal = display_output == ":0"

-- Execute clipboard setup only if running on WSL
-- Otherwise it will work without this on Linux

-- Problem: clip.exe reads stdin as the Windows console code page (CP437), not UTF-8.
-- So accented chars like É (UTF-8: 0xC3 0x89) became mojibake (├⌐) in the clipboard.
--
-- Fix (copy): pipe through `iconv -f utf-8 -t utf-16le` before clip.exe.
--   clip.exe natively reads UTF-16LE, so no mojibake.
--   Requires: sudo apt install libc-bin   (provides /usr/bin/iconv)
--
-- Fix (paste): PowerShell's Get-Clipboard writes UTF-16LE to stdout by default.
--   Setting [Console]::OutputEncoding = UTF8 before writing makes it emit UTF-8,
--   which Neovim reads correctly. (Note: [Console]::Out.Encoding is read-only;
--   the writable property is [Console]::OutputEncoding.)
--
-- Result: both copy and paste handle all Unicode (French, German, etc.) correctly.
if is_wsl then
  if is_windows_terminal then
    local powershell =
      "powershell.exe -c [Console]::OutputEncoding=[System.Text.Encoding]::UTF8; [Console]::Out.Write($("
    local getClipboard = "Get-Clipboard -Raw"
    local toStringReplace = ').tostring().replace("`r", ""))'
    local pasteCmd = powershell .. getClipboard .. toStringReplace

    vim.cmd([[
      let g:clipboard = {
        \ 'name': 'WslClipboard',
        \ 'copy': {
        \   '+': ['sh', '-c', 'iconv -f utf-8 -t utf-16le | clip.exe'],
        \   '*': ['sh', '-c', 'iconv -f utf-8 -t utf-16le | clip.exe'],
        \ },
        \ 'paste': {
        \   '+': ']] .. pasteCmd .. [[',
        \   '*': ']] .. pasteCmd .. [[',
        \ },
        \ 'cache_enabled': 0,
      \ }
    ]])
  end
end
