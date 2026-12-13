#import "@preview/tiaoma:0.3.0": qrcode

// Checks the only QR-bill of the current page. Compilation stops if a check fails.
// - payload: the expected content of the QR code, or none to skip this check
// - blank-amount: whether the receipt and the payment part must show a blank amount field
#let check-bill(title, payload: none, blank-amount: false) = context {
  let images(alt) = query(image.where(alt: alt)).filter(it => it.location().page() == here().page())

  let codes = images("qr_code")
  assert.eq(codes.len(), 1, message: title + ": expected one QR code")
  if payload != none {
    // The QR code is an SVG, so the same content gives the same source. The line break that
    // follows the trailer is optional when there is no billing information.
    let accepted = (payload, payload.trim("\n", at: end)).map(data => qrcode(data, options: (option-1: 2)).source)
    assert(codes.first().source in accepted, message: title + ": unexpected QR code content")
  }

  let blank-fields = images("receipt_amount").len() + images("payment_amount").len()
  assert.eq(blank-fields, if blank-amount { 2 } else { 0 }, message: title + ": unexpected number of blank amount fields")
}
