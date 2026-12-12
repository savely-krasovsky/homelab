import { execFile } from "node:child_process";
import { pipeline } from "node:stream/promises";
import { promisify } from "node:util";
import { z } from "zod";
import { fail, READ_ONLY, requireConnection } from "./shared.js";

const run = promisify(execFile);

async function poppler(command, args, pdf) {
  // Keep untrusted PDFs away from the Telegram session and credentials.
  const job = run(command, [...args, "-"], {
    uid: 65534, gid: 65534, cwd: "/tmp", env: { LC_ALL: "C" },
    encoding: "buffer", timeout: 10000, maxBuffer: 5 * 1024 * 1024,
  });
  try {
    const [{ stdout }] = await Promise.all([job, pipeline([pdf], job.child.stdin)]);
    return stdout;
  } catch {
    throw new Error("Cannot render this PDF. Check for encryption or a damaged file.");
  }
}

async function pdfPage(pdf, page) {
  const info = await poppler("/usr/bin/pdfinfo", [], pdf);
  const pages = Number(/^Pages:\s+(\d+)/m.exec(info.toString())?.[1]);
  if (!pages) throw new Error("Cannot determine the PDF page count.");
  if (page > pages) throw new Error("PDF has only " + pages + " pages.");

  const jpeg = await poppler("/usr/bin/pdftoppm", [
    "-f", String(page), "-singlefile", "-scale-to", "2000", "-jpeg",
  ], pdf);
  if (!jpeg.length) throw new Error("Empty PDF page render.");
  return { content: [
    { type: "text", text: "PDF page " + page + " of " + pages },
    { type: "image", mimeType: "image/jpeg", data: jpeg.toString("base64") },
  ] };
}

export function registerMediaTools(server, telegram) {
  server.registerTool("telegram-read-attachment", {
    description: "View a Telegram photo (JPEG, PNG, WebP) or one PDF page, including scans. Up to 20 MiB. For PDFs, follow the returned page count to read the whole document.",
    inputSchema: {
      chatId: z.string().min(1).describe("Chat ID or username"),
      messageId: z.number().int().positive().describe("Message containing the attachment"),
      page: z.number().int().positive().default(1).describe("PDF page number, starting at 1"),
    },
    annotations: READ_ONLY,
  }, async ({ chatId, messageId, page }) => {
    const error = await requireConnection(telegram);
    if (error) return fail(new Error(error));
    try {
      const { buffer, mimeType } = await telegram.downloadMediaBounded(chatId, messageId, {
        maxBytes: 20 * 1024 * 1024,
      });
      if (buffer.subarray(0, 5).toString() === "%PDF-") return await pdfPage(buffer, page);
      if (!["image/jpeg", "image/png", "image/webp"].includes(mimeType)) {
        throw new Error("Only JPEG, PNG, WebP and PDF attachments are supported.");
      }
      if (page !== 1) throw new Error("Photos have only one page.");
      return { content: [{ type: "image", mimeType, data: buffer.toString("base64") }] };
    } catch (error) {
      return fail(error);
    }
  });
}
