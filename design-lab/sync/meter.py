"""Count downstream TCP payload on loopback, never log request or row contents."""
import asyncio
import os
from pathlib import Path

counter = Path(os.environ["LAB_DIR"]) / "downstream"
total = 0


async def relay(source, target, count):
    global total
    try:
        while chunk := await source.read(65536):
            if count:
                total += len(chunk)
                temp = counter.with_suffix(".tmp")
                temp.write_text(str(total))
                temp.replace(counter)
            target.write(chunk)
            await target.drain()
    except ConnectionError:
        pass
    finally:
        target.close()


async def accept(reader, writer):
    upstream, outgoing = await asyncio.open_connection("127.0.0.1", 18080)
    await asyncio.gather(relay(reader, outgoing, False), relay(upstream, writer, True))


async def main():
    server = await asyncio.start_server(accept, "127.0.0.1", 18081)
    counter.write_text("0")
    async with server:
        await server.serve_forever()


asyncio.run(main())
