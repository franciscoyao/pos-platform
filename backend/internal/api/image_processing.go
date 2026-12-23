package api

import (
	"bytes"
	"image"
	"image/color"
	"image/jpeg"
	"image/png"

	ximage "golang.org/x/image/draw"
	_ "golang.org/x/image/webp"
)

type imageKindConfig struct {
	maxSide     int
	thumbSide   int
	jpegQuality int
}

var (
	productImageConfig = imageKindConfig{maxSide: 1000, thumbSide: 480, jpegQuality: 80}
	logoImageConfig    = imageKindConfig{maxSide: 512, thumbSide: 192, jpegQuality: 85}
	coverImageConfig   = imageKindConfig{maxSide: 1600, thumbSide: 640, jpegQuality: 80}
)

type processedImage struct {
	ContentType      string
	Data             []byte
	ThumbContentType string
	ThumbData        []byte
	Width            int
	Height           int
}

func fitWithin(width, height, maxSide int) (int, int) {
	if width <= 0 || height <= 0 || maxSide <= 0 {
		return width, height
	}
	if width <= maxSide && height <= maxSide {
		return width, height
	}
	if width >= height {
		nh := int(float64(height) * float64(maxSide) / float64(width))
		if nh < 1 {
			nh = 1
		}
		return maxSide, nh
	}
	nw := int(float64(width) * float64(maxSide) / float64(height))
	if nw < 1 {
		nw = 1
	}
	return nw, maxSide
}

func scaleImage(src image.Image, width, height int, opaque bool) image.Image {
	if opaque {
		dst := image.NewRGBA(image.Rect(0, 0, width, height))
		ximage.CatmullRom.Scale(dst, dst.Bounds(), src, src.Bounds(), ximage.Src, nil)
		return dst
	}
	dst := image.NewNRGBA(image.Rect(0, 0, width, height))
	ximage.CatmullRom.Scale(dst, dst.Bounds(), src, src.Bounds(), ximage.Src, nil)
	return dst
}

func isOpaque(img image.Image) bool {
	type opaquer interface{ Opaque() bool }
	if o, ok := img.(opaquer); ok {
		return o.Opaque()
	}
	return false
}

func flattenOntoWhite(img image.Image) image.Image {
	b := img.Bounds()
	dst := image.NewRGBA(image.Rect(0, 0, b.Dx(), b.Dy()))
	for y := 0; y < b.Dy(); y++ {
		for x := 0; x < b.Dx(); x++ {
			r, g, bl, a := img.At(b.Min.X+x, b.Min.Y+y).RGBA()
			if a == 0 {
				dst.SetRGBA(x, y, color.RGBA{R: 255, G: 255, B: 255, A: 255})
				continue
			}
			// Composite the source over white using its alpha channel.
			af := float64(a) / 65535.0
			dst.SetRGBA(x, y, color.RGBA{
				R: uint8(float64(r)/257.0*af + 255.0*(1-af)),
				G: uint8(float64(g)/257.0*af + 255.0*(1-af)),
				B: uint8(float64(bl)/257.0*af + 255.0*(1-af)),
				A: 255,
			})
		}
	}
	return dst
}

func encodeImage(img image.Image, contentType string, quality int) ([]byte, string, error) {
	if contentType == "image/png" {
		var buf bytes.Buffer
		enc := png.Encoder{CompressionLevel: png.BestCompression}
		if err := enc.Encode(&buf, img); err != nil {
			return nil, "", err
		}
		return buf.Bytes(), "image/png", nil
	}
	src := img
	if !isOpaque(img) {
		src = flattenOntoWhite(img)
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, src, &jpeg.Options{Quality: quality}); err != nil {
		return nil, "", err
	}
	return buf.Bytes(), "image/jpeg", nil
}

// optimizeImage decodes JPEG/PNG/WebP, bounds the main image and builds a small
// thumbnail. Undecodable payloads (for example synthetic test bytes) are kept
// as-is so existing upload contracts stay intact.
func optimizeImage(data []byte, sourceContentType string, cfg imageKindConfig) (processedImage, bool) {
	img, _, err := image.Decode(bytes.NewReader(data))
	if err != nil {
		return processedImage{}, false
	}
	bounds := img.Bounds()
	srcW, srcH := bounds.Dx(), bounds.Dy()
	if srcW <= 0 || srcH <= 0 {
		return processedImage{}, false
	}
	outFormat := "image/jpeg"
	if sourceContentType == "image/png" {
		outFormat = "image/png"
	}
	mainW, mainH := fitWithin(srcW, srcH, cfg.maxSide)
	mainImg := img
	if mainW != srcW || mainH != srcH {
		mainImg = scaleImage(img, mainW, mainH, outFormat != "image/png" || isOpaque(img))
	}
	mainData, mainType, err := encodeImage(mainImg, outFormat, cfg.jpegQuality)
	if err != nil {
		return processedImage{}, false
	}
	// Avoid inflating an already-efficient image that needed no downscale.
	if mainW == srcW && mainH == srcH && len(mainData) > len(data) && sourceContentType == mainType {
		mainData = data
		mainType = sourceContentType
	}
	thumbW, thumbH := fitWithin(srcW, srcH, cfg.thumbSide)
	thumbImg := scaleImage(img, thumbW, thumbH, outFormat != "image/png" || isOpaque(img))
	thumbData, thumbType, err := encodeImage(thumbImg, outFormat, cfg.jpegQuality-5)
	if err != nil {
		return processedImage{}, false
	}
	return processedImage{
		ContentType: mainType, Data: mainData, ThumbContentType: thumbType, ThumbData: thumbData,
		Width: mainW, Height: mainH,
	}, true
}
