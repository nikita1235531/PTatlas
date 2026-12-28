// Only needed after replacing bee artwork. Run with Node 24 and sharp.
const fs = require("node:fs");
const zlib = require("node:zlib");
const sharp = require("sharp");

async function pack() {
    const themes = await sharp("assets/UniverseBees.png").resize(352,352).png().toBuffer();
    const turns = await sharp("assets/UniverseBeesTurn.png").resize(352,352).png().toBuffer();
    const png = await sharp("assets/DigitalBee.png")
        .extend({right:352, bottom:264, background:"#00000000"})
        .composite([{input:themes,top:0,left:352}, {input:turns,top:352,left:352}]).png({palette:true,colours:256,dither:0}).toBuffer();
    const { data, info } = await sharp(png).ensureAlpha().raw().toBuffer({ resolveWithObject: true });
    if (info.width !== 704 || info.height !== 704 || info.channels !== 4)
        throw new Error("Expected a 704 x 704 RGBA sheet");
    const pixels = zlib.zstdCompressSync(data);
    if (!zlib.zstdDecompressSync(pixels).equals(data)) throw new Error("Pixel roundtrip failed");
    fs.writeFileSync("src/library/elements/bee_atlas.luau", [
        "-- Generated from DigitalBee and UniverseBees by .vscode/pack_bee.cjs",
        "return {",
        "\tWidth = 352,",
        "\tHeight = 220, SheetWidth = 704, SheetHeight = 704,",
        '\tPng = "' + png.toString("base64") + '",',
        '\tPixels = "' + pixels.toString("base64") + '",',
        "}", ""
    ].join("\n"));
}
pack().catch(err => { console.error(err); process.exitCode = 1; });
