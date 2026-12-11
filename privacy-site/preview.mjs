import http from 'node:http';
import { readFile } from 'node:fs/promises';

const page = new URL('./dist/index.html', import.meta.url);
const once = process.argv.includes('--once');
const server = http.createServer(async (request, response) => {
  if (!['GET', 'HEAD'].includes(request.method) || request.url !== '/') {
    response.writeHead(404).end('Not found');
    return;
  }
  try {
    const html = await readFile(page);
    response.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    response.end(request.method === 'HEAD' ? undefined : html);
  } catch {
    response.writeHead(500).end('Page unavailable');
  }
  if (once) server.close();
});
server.listen(0, '127.0.0.1', () => {
  console.log(`Local: http://127.0.0.1:${server.address().port}/`);
});
