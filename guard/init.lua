-- guard/init.lua — Ultra-fast Edge Prompt Injection, PII Redaction & LLM Output Guardrails in Pure Lua
local rules = require("guard.rules")

local M = {
  version = "1.0.0",
}

--- Inspects a prompt or tool input for prompt injection and jailbreak risk.
-- @param text string
-- @param opts table|nil { block_threshold = 40 }
-- @return table { allowed = bool, risk_score = int, level = string, matches = table }
function M.inspect(text, opts)
  opts = opts or {}
  local threshold = opts.block_threshold or 40
  local lower = (text or ""):lower()
  local score = 0
  local matches = {}

  for _, rule in ipairs(rules.injection_rules) do
    if lower:find(rule.pattern) then
      score = score + rule.weight
      matches[#matches + 1] = rule.id
    end
  end

  if score > 100 then score = 100 end
  local level = "low"
  if score >= 60 then
    level = "high"
  elseif score >= 30 then
    level = "medium"
  end

  return {
    allowed = score < threshold,
    risk_score = score,
    level = level,
    matches = matches,
  }
end

--- Redacts API keys, tokens, emails, and CPF PII from text before sending to an LLM.
-- @param text string
-- @return string sanitized, number total_redactions, table types_found
function M.redact(text)
  local out = text or ""
  local total = 0
  local types_found = {}

  for _, r in ipairs(rules.redact_rules) do
    local replaced, count = out:gsub(r.pattern, r.token)
    if count > 0 then
      out = replaced
      total = total + count
      types_found[#types_found + 1] = r.id
    end
  end

  return out, total, types_found
end

--- Fast BPE token count approximation (~4 chars/token).
function M.estimate_tokens(text)
  if not text or #text == 0 then return 0 end
  return math.floor((#text + 3) / 4)
end

--- Extracts a raw JSON object/array from markdown-fenced or prose-wrapped LLM output.
function M.extract_json(text)
  if not text then return nil end
  local fenced = text:match("```json%s*(.-)%s*```") or text:match("```%s*(.-)%s*```")
  if fenced and (fenced:sub(1, 1) == "{" or fenced:sub(1, 1) == "[") then
    return fenced
  end
  local obj = text:match("(%b{})")
  if obj then return obj end
  local arr = text:match("(%b[])")
  if arr then return arr end
  return nil
end

return M
