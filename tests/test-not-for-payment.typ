#import "../payqr-swiss.typ": languages, swiss-qr-bill
#import "checks.typ": check-bill

// A bill without an amount and a "DO NOT USE FOR PAYMENT" notification (chapter 4.4 of the
// Swiss Implementation Guidelines). Compiling this file is the test: every bill is checked
// with assertions on the content of its QR code and on its blank amount fields.
//
// These are the cases without an official sample that the package can reproduce. The English
// notification of figure 12 is checked in test-all.typ (Nr. 49).

#set page(paper: "a4", margin: 2.5cm)

// The bill of figure 12
#let bill = swiss-qr-bill.with(
  account: "CH4431999123000889012",
  creditor-name: "Max Muster & Söhne",
  creditor-street: "Musterstrasse",
  creditor-building: "123",
  creditor-postal-code: "8000",
  creditor-city: "Seldwyla",
  debtor-name: "Simon Muster",
  debtor-street: "Musterstrasse",
  debtor-building: "1",
  debtor-postal-code: "8000",
  debtor-city: "Seldwyla",
  reference-type: "QRR",
  reference: "210000000003139471430009017",
)

#let payload(amount: "", message: "", billing-info: "") = (
  "SPC", "0200", "1", "CH4431999123000889012",
  "S", "Max Muster & Söhne", "Musterstrasse", "123", "8000", "Seldwyla", "CH",
  "", "", "", "", "", "", "",
  amount, "CHF",
  "S", "Simon Muster", "Musterstrasse", "1", "8000", "Seldwyla", "CH",
  "QRR", "210000000003139471430009017",
  message, "EPD", billing-info,
).join("\n")

// Renders `body` on its own page and checks it against the expected payload
#let check(title, body, expected, blank-amount: false) = page[
  #heading(title)
  #place(bottom + center, dy: 2.5cm, body)
  #check-bill(title, payload: expected, blank-amount: blank-amount)
]

#check(
  "Without an amount",
  bill(language: "de"),
  payload(amount: ""),
  blank-amount: true,
)

// Table 10 of the guidelines
#let official-texts = (
  de: "NICHT ZUR ZAHLUNG VERWENDEN",
  fr: "NE PAS UTILISER POUR LE PAIEMENT",
  it: "NON UTILIZZARE PER IL PAGAMENTO",
  en: "DO NOT USE FOR PAYMENT",
  rm: "BETG DUVRAR PER IL PAJAMENT",
)

#for code in languages.keys().filter(code => code != "en") {
  check(
    "Not for payment (" + code + ")",
    bill(not-for-payment: true, language: code),
    payload(amount: "0.00", message: official-texts.at(code)),
  )
}

#check(
  "Not for payment, language from text.lang",
  {
    set text(lang: "fr")
    bill(not-for-payment: true)
  },
  payload(amount: "0.00", message: official-texts.fr),
)

#check(
  "Not for payment, billing information in the QR code only",
  bill(
    not-for-payment: true,
    billing-info: "//S1/10/10201409/11/190512",
    print-billing-info: false,
    language: "en",
  ),
  payload(amount: "0.00", message: official-texts.en, billing-info: "//S1/10/10201409/11/190512"),
)
