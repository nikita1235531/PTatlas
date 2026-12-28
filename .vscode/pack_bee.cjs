// Only needed after replacing assets/DigitalBee.png. Run with Node 24 and sharp.
const fs = require("node:fs");
const zlib = require("node:zlib");
const sharp = require("sharp");

async function pack() {
    const png = fs.readFileSync("assets/DigitalBee.png");
    const { data, info } = await sharp(png).ensureAlpha().raw().toBuffer({ resolveWithObject: true });
    if (info.width !== 352 || info.height !== 440 || info.channels !== 4)
        throw new Error("Expected two 352 x 220 frames, idle above hover");
    const pixels = zlib.zstdCompressSync(data);
    if (!zlib.zstdDecompressSync(pixels).equals(data)) throw new Error("Pixel roundtrip failed");
    fs.writeFileSync("src/library/elements/bee_atlas.luau", [
        "-- Generated from assets/DigitalBee.png by .vscode/pack_bee.cjs",
        "return {",
        "\tWidth = 352,",
        "\tHeight = 220,",
        '\tPng = "' + png.toString("base64") + '",',
        '\tPixels = "' + pixels.toString("base64") + '",',
        "}", ""
    ].join("\n"));
}
pack().catch(err => { console.error(err); process.exitCode = 1; });
