import { streamMini } from "./stream.js"
import { defineHexConfig } from "@hex/commands"

export default defineHexConfig({
  transformations: {
    "stream-mini": streamMini,
    "trailing-space": {
      name: "Add one trailing space",
      transform(text, context) {
        if (context.source !== "dictation" || !text.trim() || /[\r\n][ \t]*$/.test(text)) return text
        return text.replace(/[ \t]+$/, "") + " "
      },
    },
  },
})
