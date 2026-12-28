// Only needed after replacing either bee artwork. Run with Node 24 and sharp.
const fs = require("node:fs");
const zlib = require("node:zlib");
const sharp = require("sharp");

async function pack() {
    const themes = await sharp("assets/UniverseBees.png").resize(352,352).png().toBuffer();
    const png = await sharp("assets/DigitalBee.png")
        .extend({bottom:352, background:"#00000000"})
        .composite([{input:themes,top:440,left:0}]).png({palette:true,colours:256,dither:0}).toBuffer();
    const { data, info } = await sharp(png).ensureAlpha().raw().toBuffer({ resolveWithObject: true });
    if (info.width !== 352 || info.height !== 792 || info.channels !== 4)
        throw new Error("Expected two 352 x 220 frames, idle above hover");
    const pixels = zlib.zstdCompressSync(data);
    if (!zlib.zstdDecompressSync(pixels).equals(data)) throw new Error("Pixel roundtrip failed");
    fs.writeFileSync("src/library/elements/bee_atlas.luau", [
        "-- Generated from DigitalBee and UniverseBees by .vscode/pack_bee.cjs",
        "return {",
        "\tWidth = 352,",
        "\tHeight = 220, SheetHeight = 792,",
        '\tPng = "' + png.toString("base64") + '",',
        '\tPixels = "' + pixels.toString("base64") + '",',
        "}", ""
    ].join("\n"));
}
pack().catch(err => { console.error(err); process.exitCode = 1; });
