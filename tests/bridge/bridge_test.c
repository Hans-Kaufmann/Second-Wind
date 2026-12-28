// Can software send bits over an SLI bridge? For two cards with the GP102 chip (GTX 1080 Ti), native Linux, as root.
//
// NVIDIA's open driver finds an SLI bridge by setting a wire on one card and reading it on the other
// (kdispDetectSliLink_v04_00 in open-gpu-kernel-modules). This program does the same on Pascal, and then sends text.
//   look              reads only: which SLI wires does each card's BIOS name, and what state are they in?
//   switch --yes      sets the wire on one card and reads it on the other, both ways, then puts everything back
//   message --yes     sends a text both ways and measures how fast it still arrives correctly
//   --rom FILE        (look) read a saved BIOS file instead of the cards
//   --simulate        two pretend cards joined by a bridge, --no-bridge takes it away
//
// Where the facts come from:
//   the list of wires in the BIOS:  NVIDIA's DCB 4.x specification, GPIO function 64 "SLI Raster Sync A"
//   register 0xd610 + 4*line:       Linux nouveau, gf119_gpio_drive and gf119_gpio_sense, which GP102 uses through gk104_gpio
//   bits 0-7 who drives the wire (0 = software), 12 level to send, 13 = 1 for input, 14 level on the wire
#include <errno.h>
#include <fcntl.h>
#include <dirent.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>

#define GPIO(line)  (0xd610 + 4*(line))
#define GPIO_UPDATE 0xd604
#define SEL         0x000000ffu
#define OUT         0x00001000u
#define INPUT       0x00002000u
#define LEVEL       0x00004000u
#define MAPPED      0x10000

struct wire { int line, func, dedicated, out_sel; };
struct card {
    char pci[32]; volatile uint32_t * reg; uint32_t chip;
    uint8_t * rom; size_t rom_size; struct wire w[64]; int n, ver;
    int line; uint32_t saved; int changed;
};
static struct card C[2];
static int sim, sim_bridge = 1, sim_fight;
static uint32_t sim_reg[2][32];

// ---- two pretend cards: the wires of line 11 on card 0 and line 13 on card 1 are joined by the bridge, with a weak pull-up ----
static const int sim_line[2] = { 11, 13 };
static int sim_drives(int c) { const uint32_t v = sim_reg[c][sim_line[c]]; return !(v & INPUT) && (v & SEL) == 0; }
static int sim_level(int c, int line) {
    if (line != sim_line[c]) return 1;
    const int me = sim_drives(c), other = sim_bridge && sim_drives(1 - c);
    const int a = !!(sim_reg[c][line] & OUT), b = !!(sim_reg[1 - c][sim_line[1 - c]] & OUT);
    if (me && other) sim_fight++;
    return me ? a : other ? b : 1;
}

static uint32_t rd(struct card * c, uint32_t r) {
    if (!sim) return c->reg[r/4];
    const int i = (int) (c - C);
    if (r == 0) return 0x132000a1;
    if (r >= GPIO(0) && r < GPIO(32)) { const int l = (r - GPIO(0))/4; return (sim_reg[i][l] & ~LEVEL) | (sim_level(i, l) ? LEVEL : 0); }
    return 0;
}
static void wr(struct card * c, uint32_t r, uint32_t v) {
    if (!sim) { c->reg[r/4] = v; return; }
    if (r >= GPIO(0) && r < GPIO(32)) sim_reg[c - C][(r - GPIO(0))/4] = v & ~LEVEL;
    for (int i = 0; i < 2; i++) (void) sim_level(i, sim_line[i]); // notices two cards driving at once
}
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + 1e-9*t.tv_nsec; }
static void wait_us(double us) { const double t = now(); while ((now() - t)*1e6 < us) { } }

// ---- the BIOS: find the table of wires ----
static uint32_t le(const uint8_t * p, int n) { uint32_t v = 0; for (int i = 0; i < n; i++) v |= (uint32_t) p[i] << 8*i; return v; }
static int parse_rom(struct card * c) {
    c->n = 0;
    for (size_t b = 0; b + 0x200 < c->rom_size; b++) {
        const uint8_t * r = c->rom + b;
        if (r[0] != 0x55 || r[1] != 0xaa) continue;
        const size_t left = c->rom_size - b, dcb = le(r + 0x36, 2);
        if (dcb < 0x40 || dcb + 16 > left || le(r + dcb + 6, 4) != 0x4edcbdcb) continue;
        const size_t g = le(r + dcb + 10, 2);
        if (!g || g + 4 > left) continue;
        c->ver = r[g]; const int hdr = r[g + 1], cnt = r[g + 2], len = r[g + 3];
        if ((c->ver != 0x40 && c->ver != 0x41) || len < 4 || g + hdr + (size_t) cnt*len > left) continue;
        for (int i = 0; i < cnt && c->n < 64; i++) {
            const uint32_t e = le(r + g + hdr + i*len, 4); const int f = e >> 8 & 0xff;
            if (f == 0xff) continue;
            c->w[c->n++] = (struct wire) { c->ver == 0x41 ? e & 0x3f : e & 0x1f, f, c->ver == 0x41 ? e >> 6 & 1 : 0, e >> 16 & 0xff };
        }
        return 1;
    }
    return 0;
}
static const char * name(int f) {
    switch (f) {
        case 64: return "SLI Raster Sync A, carried across the SLI bus"; case 65: return "SLI Raster Sync B, carried across the SLI bus";
        case 66: return "Swap Ready In A"; case 67: return "Swap Ready Out"; case 112: return "Swap Ready In B"; case 114: return "Swap Ready Out B";
        case 86: return "LED for the active card in SLI"; case 131: return "SLI bridge LED brightness"; default: return NULL;
    }
}
static const struct wire * find(const struct card * c, int f) { for (int i = 0; i < c->n; i++) if (c->w[i].func == f && !c->w[i].dedicated && c->w[i].line < 32) return &c->w[i]; return NULL; }

static uint8_t * slurp(const char * path, size_t * size) {
    FILE * f = fopen(path, "rb"); if (!f) return NULL;
    uint8_t * b = malloc(4 << 20); *size = fread(b, 1, 4 << 20, f); fclose(f);
    if (!*size) { free(b); return NULL; }
    return b;
}
static int put(const char * path, const char * s) { const int f = open(path, O_WRONLY); if (f < 0) return 0; const int ok = write(f, s, strlen(s)) > 0; close(f); return ok; }

// a small BIOS for the pretend cards, so that the reader above is tested too
static void sim_rom(struct card * c, int line) {
    c->rom_size = 4096; c->rom = calloc(1, c->rom_size); uint8_t * r = c->rom + 0x400; // some files have a header in front
    r[0] = 0x55; r[1] = 0xaa; r[0x36] = 0x00; r[0x37] = 0x02;
    uint8_t * d = r + 0x200; d[0] = 0x41; d[1] = 0x23; d[6] = 0xcb; d[7] = 0xbd; d[8] = 0xdc; d[9] = 0x4e; d[10] = 0x00; d[11] = 0x03;
    uint8_t * g = r + 0x300; g[0] = 0x41; g[1] = 6; g[2] = 5; g[3] = 5;
    const uint8_t e[5][5] = { { 4, 9, 0, 0, 0xf }, { (uint8_t) line, 64, 0x40, 0, 0 }, { 0x40, 66, 0, 0, 1 }, { 0, 0xff, 0, 0, 0 }, { 21, 131, 0x5c, 0, 0xf } };
    memcpy(g + 6, e, sizeof(e));
}

static int driver_of(const struct card * c, char * out, size_t n) {
    char p[160], l[256]; snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/driver", c->pci);
    const ssize_t k = readlink(p, l, sizeof(l) - 1); if (k <= 0) return 0;
    l[k] = 0; snprintf(out, n, "%s", strrchr(l, '/') ? strrchr(l, '/') + 1 : l); return 1;
}
static int find_cards(void) {
    if (sim) { for (int i = 0; i < 2; i++) { snprintf(C[i].pci, sizeof(C[i].pci), "pretend card %d", i); C[i].chip = 0x132; sim_rom(&C[i], sim_line[i]); sim_reg[i][sim_line[i]] = 0x40 | INPUT; } return 2; }
    char names[16][32]; int n = 0; DIR * d = opendir("/sys/bus/pci/devices"); struct dirent * e;
    while (d && (e = readdir(d)) && n < 16) {
        char p[320], v[32] = "", k[32] = ""; FILE * f;
        snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/vendor", e->d_name); if ((f = fopen(p, "r"))) { if (!fgets(v, sizeof(v), f)) v[0] = 0; fclose(f); }
        snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/class", e->d_name);  if ((f = fopen(p, "r"))) { if (!fgets(k, sizeof(k), f)) k[0] = 0; fclose(f); }
        if (strtoul(v, NULL, 16) == 0x10de && strtoul(k, NULL, 16) >> 16 == 3) snprintf(names[n++], 32, "%.31s", e->d_name);
    }
    if (d) closedir(d);
    if (n != 2) { printf("Found %d NVIDIA cards, this needs exactly two.\n", n); return 0; }
    if (strcmp(names[0], names[1]) > 0) { char t[32]; memcpy(t, names[0], 32); memcpy(names[0], names[1], 32); memcpy(names[1], t, 32); }
    for (int i = 0; i < 2; i++) snprintf(C[i].pci, sizeof(C[i].pci), "%s", names[i]);
    return 2;
}
static int load(struct card * c, int writable) {
    if (sim) return parse_rom(c);
    char p[160], drv[64];
    if (!c->rom) {
        snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/rom", c->pci); put(p, "1"); c->rom = slurp(p, &c->rom_size); put(p, "0");
        if (!c->rom) printf("%s: could not read the BIOS (%s)\n", c->pci, strerror(errno));
    }
    const int ok = c->rom && parse_rom(c);
    if (c->rom && !ok) printf("%s: no list of wires found in the BIOS (%zu bytes)\n", c->pci, c->rom_size);
    if (!driver_of(c, drv, sizeof(drv))) { snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/enable", c->pci); put(p, "1"); }
    snprintf(p, sizeof(p), "/sys/bus/pci/devices/%s/resource0", c->pci);
    const int f = open(p, (writable ? O_RDWR : O_RDONLY) | O_SYNC); void * m = MAP_FAILED;
    if (f >= 0) { m = mmap(NULL, MAPPED, writable ? PROT_READ | PROT_WRITE : PROT_READ, MAP_SHARED, f, 0); }
    if (m == MAP_FAILED) { printf("%s: cannot open the card's registers (%s)\n", c->pci, strerror(errno)); if (f >= 0) close(f); return ok; }
    close(f); c->reg = m; c->chip = rd(c, 0) >> 20 & 0x1ff;
    return ok;
}

// ---- setting and reading the wire ----
static void gpio(struct card * c, uint32_t v) { wr(c, GPIO(c->line), v); wr(c, GPIO_UPDATE, rd(c, GPIO_UPDATE) | 1); (void) rd(c, GPIO(c->line)); }
static void listen_only(struct card * c) { c->changed = 1; gpio(c, (c->saved & ~(SEL | OUT | LEVEL)) | INPUT); }
static void drive(struct card * c, int bit)  { gpio(c, (c->saved & ~(SEL | OUT | INPUT | LEVEL)) | (bit ? OUT : 0)); }
static int  wire_level(struct card * c) { return !!(rd(c, GPIO(c->line)) & LEVEL); }
static int stuck = 0; // a wire did not go back to its old state
static void restore(void) {
    for (int i = 0; i < 2; i++) if (C[i].changed) listen_only(&C[i]); // nobody drives while the old state comes back
    for (int i = 0; i < 2; i++) if (C[i].changed) {
        gpio(&C[i], C[i].saved & ~LEVEL); C[i].changed = 0;
        const int same = ((rd(&C[i], GPIO(C[i].line)) ^ C[i].saved) & (SEL | OUT | INPUT)) == 0; stuck |= !same;
        printf("%s: wire %d is %s\n", C[i].pci, C[i].line, same ? "back as it was" : "NOT back as it was, restart the PC");
    }
}
static void on_signal(int s) { restore(); _exit(stuck ? 3 : 128 + s); }

static int follow(struct card * a, struct card * b, int bits, double us, int really) { // how many of the bits arrive
    int ok = 0; static unsigned x = 12345;
    for (int i = 0; i < bits; i++) {
        x = x*1103515245u + 12345u; const int bit = x >> 16 & 1;
        if (really) drive(a, bit); else gpio(a, (a->saved & ~(SEL | OUT | LEVEL)) | INPUT | (bit ? OUT : 0)); // the control: everything the same, but the card does not drive
        wait_us(us); ok += wire_level(b) == bit;
    }
    listen_only(a); return ok;
}
static int send_text(struct card * a, struct card * b, const char * text, double us, char * got, double * rate) {
    const int n = (int) strlen(text); int bad = 0; memset(got, 0, n + 1); const double t = now();
    for (int i = 0; i < 8*n; i++) { const int bit = text[i/8] >> (7 - i%8) & 1; drive(a, bit); wait_us(us); const int r = wire_level(b); got[i/8] |= r << (7 - i%8); bad += r != bit; }
    *rate = 8*n/(now() - t); listen_only(a);
    for (int i = 0; i < n; i++) if (got[i] < 32 || got[i] > 126) got[i] = '?';
    return bad;
}

int main(int argc, char ** argv) {
    const char * cmd = argc > 1 ? argv[1] : "", * rom = NULL; int yes = 0;
    for (int i = 2; i < argc; i++) {
        if (!strcmp(argv[i], "--yes")) yes = 1; else if (!strcmp(argv[i], "--simulate")) sim = 1; else if (!strcmp(argv[i], "--no-bridge")) sim_bridge = 0;
        else if (!strcmp(argv[i], "--rom") && i + 1 < argc) rom = argv[++i]; else { printf("unknown: %s\n", argv[i]); return 2; }
    }
    const int look = !strcmp(cmd, "look"), sw = !strcmp(cmd, "switch"), msg = !strcmp(cmd, "message");
    if (!look && !sw && !msg) { printf("use: bridge_test look | switch --yes | message --yes\n"); return 2; }
    setvbuf(stdout, NULL, _IOLBF, 0);

    if (rom) {
        C[0].rom = slurp(rom, &C[0].rom_size); snprintf(C[0].pci, sizeof(C[0].pci), "BIOS file");
        if (!C[0].rom || !parse_rom(&C[0])) { printf("no list of wires found in %s\n", rom); return 1; }
        printf("list version %x.%x, %d wires\n", C[0].ver >> 4, C[0].ver & 15, C[0].n);
        for (int i = 0; i < C[0].n; i++) { const struct wire * w = &C[0].w[i]; printf("  %s %2d  function %3d  %s\n", w->dedicated ? "inside " : "wire   ", w->line, w->func, name(w->func) ? name(w->func) : ""); }
        return 0;
    }
    if (!sim && geteuid() != 0) { printf("This needs root: sudo %s %s\n", argv[0], cmd); return 1; }
    if (!find_cards()) return 1;
    char lock[128] = ""; FILE * lf = fopen("/sys/kernel/security/lockdown", "r"); if (lf) { if (!fgets(lock, sizeof(lock), lf)) lock[0] = 0; fclose(lf); }
    if (!sim && lock[0] && !strstr(lock, "[none]")) printf("Note: the kernel is locked down (%s), reading the cards may be refused.\n", strtok(lock, "\n"));

    int have = 1;
    for (int i = 0; i < 2; i++) have &= load(&C[i], !look);
    for (int i = 0; i < 2; i++) {
        struct card * c = &C[i]; char drv[64] = "none"; if (!sim) driver_of(c, drv, sizeof(drv));
        printf("\n%s  chip %03x%s  driver: %s\n", c->pci, c->chip, c->chip == 0x132 ? " (GP102)" : "", drv);
        for (int k = 0; k < c->n; k++) {
            const struct wire * w = &c->w[k]; if (!name(w->func)) continue;
            printf("  %s %2d  function %3d  %s\n", w->dedicated ? "inside " : "wire   ", w->line, w->func, name(w->func));
            if (!w->dedicated && w->line < 32 && (c->reg || sim)) { const uint32_t v = rd(c, GPIO(w->line)); printf("              state %08x: %s, %s, level %d\n", v, (v & SEL) ? "run by the card" : "run by software", v & INPUT ? "input" : "output", !!(v & LEVEL)); }
        }
    }
    printf("\n");
    if (look) { if (!have) return 1; const int ok = find(&C[0], 64) && find(&C[1], 64); printf("%s\n", ok ? "Both cards have the SLI Raster Sync A wire. Nothing was changed." : "At least one card does not name a usable SLI Raster Sync A wire. Nothing was changed."); return !ok; }

    // ---- from here on wires are switched ----
    if (!yes) { printf("This switches a wire on both cards. Add --yes if that is what you want.\n"); return 2; }
    const struct wire * w[2];
    for (int i = 0; i < 2; i++) {
        char drv[64];
        if (!sim && driver_of(&C[i], drv, sizeof(drv))) { printf("%s is in use by the driver %s. Not touching it.\n", C[i].pci, drv); return 1; }
        if (C[i].chip != 0x132) { printf("%s: this is not the chip this was written for. Not touching it.\n", C[i].pci); return 1; }
        if (!(w[i] = find(&C[i], 64))) { printf("%s: no SLI Raster Sync A wire. Not touching it.\n", C[i].pci); return 1; }
        C[i].line = w[i]->line; C[i].saved = rd(&C[i], GPIO(C[i].line));
        if (C[i].saved == 0xffffffffu) { printf("%s does not answer. Not touching it.\n", C[i].pci); return 1; }
    }
    signal(SIGINT, on_signal); signal(SIGTERM, on_signal); signal(SIGHUP, on_signal); signal(SIGALRM, on_signal); atexit(restore); alarm(60);

    // both cards listen first, so that two cards never drive the same wire
    listen_only(&C[0]); listen_only(&C[1]); wait_us(1000);
    for (int i = 0; i < 2; i++) if (!(rd(&C[i], GPIO(C[i].line)) & INPUT)) { printf("%s: the wire did not turn into an input. Stopping.\n", C[i].pci); return 1; }
    printf("Both cards listen. Resting level: %d on card 0, %d on card 1.\n", wire_level(&C[0]), wire_level(&C[1]));

    int good = 1;
    if (sw) for (int d = 0; d < 2; d++) {
        struct card * a = &C[d], * b = &C[1 - d]; int s[4];
        for (int i = 0; i < 4; i++) { drive(a, !(i & 1)); wait_us(1000); s[i] = wire_level(b); }
        listen_only(a); wait_us(1000);
        const int real = follow(a, b, 1000, 20, 1), ctl = follow(a, b, 1000, 20, 0), ok = s[0] == 1 && s[1] == 0 && s[2] == 1 && s[3] == 0 && real == 1000;
        printf("card %d to card %d: sent 1 0 1 0, read %d %d %d %d. Random bits: %d of 1000 arrived. Control without driving: %d of 1000. %s\n", d, 1 - d, s[0], s[1], s[2], s[3], real, ctl,
               ok && ctl < 900 ? "THE BITS CROSS" : "no link seen");
        good &= ok && ctl < 900;
    }
    if (msg) for (int d = 0; d < 2; d++) {
        const char * text = d ? "Hello back from card 1. The bridge still works." : "Hello from card 0, sent over the SLI bridge.";
        for (double us = 20; us >= 0; us = us > 1 ? us/2 - (us/2 < 1 ? us/2 - 1 : 0) : us - 1) {
            char got[128]; double rate; const int bad = send_text(&C[d], &C[1 - d], text, us, got, &rate);
            printf("card %d to card %d, %4.1f us per bit: %3d wrong, %6.0f bits per second: \"%s\"\n", d, 1 - d, us, bad, rate, got);
            if (us == 20) good &= bad == 0;
        }
    }
    alarm(0); printf("\n%s\n", good ? "RESULT: data crossed the SLI bridge, both ways." : "RESULT: no data crossed.");
    if (sim && sim_fight) { printf("SIMULATION: both cards drove the wire at once, %d times. THAT MUST NOT HAPPEN.\n", sim_fight); good = 0; }
    restore(); return stuck ? 3 : !good;
}
