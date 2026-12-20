# Can the SLI bridge carry data?

This whole project started with the wish to use the SLI HB bridge between two GTX 1080 Ti for something new. **Nothing in this repo uses the bridge.** This page is what we found by reading, not by testing. If you know more, please open an issue.

## Short answer

Going by what NVIDIA has published, a card can pass on a picture that comes over the bridge, but there is no command to save it.

## What we found

- **The bridge is part of the display hardware.** NVIDIA's open driver calls it a video link. CUDA has no access to it.
- **No way to save a picture.** Pascal's published list of display commands ([cl987d.h](https://github.com/NVIDIA/open-gpu-doc/blob/master/classes/display/cl987d.h)) has nothing that writes an incoming or outgoing picture to memory.
- **Pictures seem to go straight through.** An NVIDIA patent ([US7796135](https://patents.google.com/patent/US7796135B1/en)) describes the pixels of the second card as "external" ones. A switch picks them, line by line, right where the picture leaves for the monitor. It was filed in 2004 and allows for other ways, so it does not prove how Pascal does it.
- **The commands around it have names, but no content.** The open driver names calls to list and switch video links (`NV0000_CTRL_CMD_GPU_GET_VIDEO_LINKS`, `NV0080_CTRL_CMD_GPU_SET_VIDLINK`), but the code behind them is left out.

## The one thing that can be saved

The display unit can write a checksum (CRC) of every picture into the card's memory. NVIDIA [documents this](https://nvidia.github.io/open-gpu-doc/Display-CRC/display-crc.txt) for Fermi to Pascal, and their open driver source has a call that reads it (`NVKMS_IOCTL_QUERY_DPY_CRC32`).

That suggests an experiment:

1. One card shows a picture we choose.
2. The picture crosses the bridge and leaves through the other card.
3. The other card reads its own checksum. If it follows our picture, data went over the bridge and ended up in the other card's memory.

It could fail, because we do not know if the checksum is taken before or after the two pictures join. **We have not tried it.** It needs native Linux with SLI on and a small program.

## Would it be useful?

Not for speed. A checksum is 4 bytes per picture, so a few hundred bytes per second on a normal screen. These cards already read each other's memory directly over PCIe at about 10 GB/s. For pictures, an HB bridge should reach about 3 GB/s.

It would show that data can be sent over an SLI bridge and read back. We have not found anybody who has done that.
