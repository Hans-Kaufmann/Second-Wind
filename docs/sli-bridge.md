# Can the SLI bridge carry data?

This whole project started with the wish to use the SLI HB bridge between two GTX 1080 Ti for something new. **Nothing else in this repo was written for the bridge.** This page is mostly what we found by reading. Of the test at the end, only the first step has run on real cards, and that one only looks. If you know more, please open an issue.

## Short answer

- **The fast part, probably not.** The bridge carries the second card's finished picture to the first card. We have found no command that saves what arrives.
- **The slow part, probably yes.** Next to the picture there are a few single wires, and software can set such a wire on one card and read it on the other. NVIDIA's own driver does exactly that to find out if a bridge is there.

## The picture

- **The bridge belongs to the display hardware.** NVIDIA's open driver calls it a video link. CUDA has no access to it.
- **It carries finished pictures.** NVIDIA [says so](https://developer.nvidia.com/blog/nvidia-turing-architecture-in-depth/): the bridge lets a second GPU "transfer its final rendered frame output to the primary GPU". Pascal uses two of these links at once.
- **No way to save a picture.** Pascal's published list of display commands ([cl987d.h](https://github.com/NVIDIA/open-gpu-doc/blob/master/classes/display/cl987d.h)) has nothing that writes an incoming picture to memory.
- **Pictures seem to go straight through.** An NVIDIA patent ([US7796135](https://patents.google.com/patent/US7796135B1/en)) describes the pixels of the second card as "external" ones. A switch picks them, line by line, right where the picture leaves for the monitor. It was filed in 2004 and allows for other ways, so it does not prove how Pascal does it.

## The single wires

To find a bridge, NVIDIA's open driver sets a wire to 1 on one card and reads it on the other, then to 0, and then the same in the other direction. It is in [kern_disp_0400.c](https://github.com/NVIDIA/open-gpu-kernel-modules/blob/main/src/nvidia/src/kernel/gpu/disp/arch/v04/kern_disp_0400.c), with the comment "Toggle GPIO on parent, and read from child". So a bit goes over the bridge and is read back, without any picture.

That code is for the generation after Pascal. But the pieces exist for the GTX 1080 Ti too:

- NVIDIA's [list of wires in the card's BIOS](https://nvidia.github.io/open-gpu-doc/DCB/DCB-4.x-Specification.html) has number 64, "SLI Raster Sync A: This signal is carried across the SLI bus", and a few more for SLI.
- The free Linux driver nouveau can [set and read such wires](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/nouveau/nvkm/subdev/gpio/gf119.c), and uses the same two functions for the GP102.

[`tests/bridge`](../tests/bridge) does NVIDIA's check on two GP102 cards and then sends a sentence. **The sending has only run on two simulated cards.** It needs native Linux, root, and cards that no driver is using. It would be slow, because the processor switches the wire bit by bit.

The first step only reads, and it has run on the two real cards. Both have the wires from NVIDIA's list, in the same places:

| wire | number and name in the list | state, the same on both cards |
| ---: | --- | --- |
| 23 | 64, SLI Raster Sync A | run by the card itself, output, 0 |
| 21 | 65, SLI Raster Sync B | run by the card itself, output, 0 |
| 22 | 66, Swap Ready In A | run by the card itself, output, 1 |
| 7 | 131, brightness of the light on the bridge | run by the card itself, input, 0 |

So the wires are there. Whether a bit set on one card arrives at the other is still open.

## The checksum

The display unit can write a checksum (CRC) of every picture into the card's memory. NVIDIA [documents this](https://nvidia.github.io/open-gpu-doc/Display-CRC/display-crc.txt) for Fermi to Pascal. It can be taken at different points, among them before the picture is prepared for the cable (RG) and after (SOR). So one card could show a chosen picture while the other one watches both checksums. If only the later one follows, the picture joined in between. We have not tried it.

## Would it be useful?

Not for speed. These cards already read each other's memory directly over PCIe at about 10 GB/s, and an HB bridge should reach about 3 GB/s with pictures. The single wires are far slower still.

It would show that software can send its own data over an SLI bridge and read it back. Apart from the driver's own check, we have not found anybody who has published that.

## Thanks

Three AI research reports (Gemini, Grok and GPT) were used to look for sources, and everything on this page was then checked at the source. Grok's pointed us to NVIDIA's driver code. The contacts of the bridge were measured in 2016 by [der8auer](https://www.youtube.com/watch?v=dqTv5fDokBI): 20 of 26 go straight from card to card, and there is no chip on it.
