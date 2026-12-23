use sha2::{Digest, Sha256};
use std::fs::File;
use std::io::{self, Read};
use std::path::Path;

/// Streaming SHA-256 (FR-08). 64KiB buffer: constant RAM on 1-core/2GB target.
pub fn sha256_file(path: &Path) -> io::Result<String> {
    let mut f = File::open(path)?;
    let mut h = Sha256::new();
    let mut buf = [0u8; 65536];
    loop {
        let n = f.read(&mut buf)?;
        if n == 0 { break; }
        h.update(&buf[..n]);
    }
    Ok(h.finalize().iter().map(|b| format!("{b:02x}")).collect())
}

/// Thumbnail (FR-02/FR-05 pipeline). ponytail: `image` crate pure-Rust now;
/// swap to libvips only if benchmark (§10) proves it faster at equal RAM.
pub fn thumbnail(input: &Path, output: &Path, max_dim: u32) -> Result<(), Box<dyn std::error::Error>> {
    let img = image::open(input)?;
    let thumb = img.thumbnail(max_dim, max_dim);
    if let Some(p) = output.parent() { std::fs::create_dir_all(p)?; }
    thumb.save(output)?;
    Ok(())
}

/// EXIF (FR-05): print tag=value lines. Async/concurrency=1 enforced by caller/job queue.
pub fn exif_tags(path: &Path) -> Result<Vec<String>, Box<dyn std::error::Error>> {
    let file = File::open(path)?;
    let mut bufread = io::BufReader::new(file);
    let exif = exif::Reader::new().read_from_container(&mut bufread)?;
    let mut out = Vec::new();
    for f in exif.fields() {
        out.push(format!("{}={}", f.tag, f.display_value().with_unit(&exif)));
    }
    Ok(out)
}

fn usage() -> ! {
    eprintln!("usage:\n  media-worker checksum <file>\n  media-worker thumb <in> <out> [max_dim=720]\n  media-worker exif <file>");
    std::process::exit(2);
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let a: Vec<String> = std::env::args().collect();
    match a.get(1).map(|s| s.as_str()) {
        Some("checksum") if a.len() == 3 => println!("{}", sha256_file(Path::new(&a[2]))?),
        Some("thumb") if a.len() >= 4 => {
            let dim: u32 = a.get(4).and_then(|s| s.parse().ok()).unwrap_or(720);
            thumbnail(Path::new(&a[2]), Path::new(&a[3]), dim)?;
        }
        Some("exif") if a.len() == 3 => {
            for line in exif_tags(Path::new(&a[2]))? { println!("{line}"); }
        }
        _ => usage(),
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn sha256_known_vector() {
        // sha256("abc") = ba7816bf...
        let p = std::env::temp_dir().join("immich_lite_abc.bin");
        std::fs::write(&p, b"abc").unwrap();
        assert_eq!(sha256_file(&p).unwrap(),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
        std::fs::remove_file(p).ok();
    }
    #[test]
    fn thumbnail_and_exif_smoke() {
        let dir = std::env::temp_dir();
        let (src, dst) = (dir.join("immich_lite_src.png"), dir.join("immich_lite_thumb.png"));
        image::RgbImage::from_pixel(100, 50, image::Rgb([200u8, 0, 0])).save(&src).unwrap();
        thumbnail(&src, &dst, 10).unwrap();
        let out = image::open(&dst).unwrap();
        assert!(out.width() <= 10 && out.height() <= 10);
        let _ = exif_tags(&src); // no EXIF in PNG: Err acceptable, must not panic
        std::fs::remove_file(&src).ok(); std::fs::remove_file(&dst).ok();
    }
}
