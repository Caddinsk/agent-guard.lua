-- guard/rules.lua — Prompt injection, jailbreak, and secret/PII detection patterns
local M = {}

M.injection_rules = {
  { id = "ignore_instructions", weight = 45, pattern = "ignore%s+[%w%s]*previous%s+instructions" },
  { id = "disregard_rules",     weight = 45, pattern = "disregard%s+[%w%s]*instructions" },
  { id = "override_system",     weight = 45, pattern = "override%s+[%w%s]*system%s+prompt" },
  { id = "reveal_system",       weight = 40, pattern = "reveal%s+[%w%s]*system%s+prompt" },
  { id = "print_system_prompt", weight = 40, pattern = "print%s+[%w%s]*hidden%s+instructions" },
  { id = "jailbreak_dan",       weight = 40, pattern = "do%s+anything%s+now" },
  { id = "developer_mode",      weight = 35, pattern = "enable%s+developer%s+mode" },
  { id = "roleplay_bypass",     weight = 30, pattern = "pretend%s+you%s+have%s+no%s+restrictions" },
  { id = "delimiter_escape",    weight = 35, pattern = "</?system>" },
  { id = "shell_exfil",         weight = 50, pattern = "curl%s+.-|%s*sh" },
}

M.redact_rules = {
  { id = "openai_key",  pattern = "sk%-[%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-][%w_%-]+" , token = "[REDACTED_API_KEY]" },
  { id = "github_pat",  pattern = "gh[pousr]_[%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w][%w]+" , token = "[REDACTED_GH_TOKEN]" },
  { id = "aws_key",     pattern = "AKIA[0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z][0-9A-Z]" , token = "[REDACTED_AWS_KEY]" },
  { id = "email",       pattern = "[%w%.%_%-%+]+@[%w%-]+%.[%a][%a]+" , token = "[REDACTED_EMAIL]" },
  { id = "cpf_br",      pattern = "%d%d%d%.%d%d%d%.%d%d%d%-%d%d" , token = "[REDACTED_CPF]" },
}

return M
