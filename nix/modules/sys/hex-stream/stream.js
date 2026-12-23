import { execFile } from "node:child_process"
import { promisify } from "node:util"
import prompts from "./stream-prompts.json"

const run = promisify(execFile)

async function clean(text) {
  const input = JSON.stringify({
    messages: [
      { role: "system", content: prompts.chat },
      { role: "user", content: "<TRANSCRIPT>" + text + "</TRANSCRIPT>" },
    ],
    temperature: 0, top_k: 1, top_p: 1, repeat_penalty: 1,
    max_tokens: 512, cache_prompt: true, chat_template_kwargs: { enable_thinking: false },
  })
  const { stdout } = await run("/home/jt/.local/share/hex-stream-mini/bin/curl", [
    "-q", "--noproxy", "*", "--fail", "--silent", "--max-time", "2",
    "--unix-socket", "/run/user/1000/hex-stream-mini/server.sock",
    "--json", "@-", "http://localhost/v1/chat/completions",
  ], { input })
  const choice = JSON.parse(stdout).choices[0]
  const result = choice.message.content.trim()
  if (choice.finish_reason !== "stop" || !result) throw new Error("Incomplete cleanup")
  return result
}

export const streamMini = {
  name: "Stream-1 Mini (local Vulkan)",
  timeout: 3000,
  async transform(text, context) {
    if (context.source !== "dictation" || !text.trim()) return text
    try {
      const words = text.trim().split(/\s+/)
      if (words.length <= 120) return await clean(text)
      const parts = []
      for (let i = 0; i < words.length; i += 120) {
        parts.push(await clean(words.slice(i, i + 120).join(" ")))
      }
      return parts.join(" ")
    } catch {
      return text
    }
  },
}
