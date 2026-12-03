import './PaymentReceiptPrint.css'

export default function PaymentReceiptPrint({ receipts = [] }) {
  if (!Array.isArray(receipts) || receipts.length === 0) {
    return null
  }

  return (
    <div className="receipt-print-document">
      {receipts.map((receipt) => (
        <section key={receipt.key} className="receipt-print__page">
          <div className="receipt-print__frame">
            {receipt.businessName || receipt.companyLines?.length > 0 ? (
              <header className="receipt-print__company-header">
                {receipt.businessName ? (
                  <h1 className="receipt-print__company-name">{receipt.businessName}</h1>
                ) : null}
                {receipt.companyLines?.length > 0 ? (
                  <div className="receipt-print__company-meta">
                    {receipt.companyLines.map((line, index) => (
                      <span key={`${index}-${line}`}>{line}</span>
                    ))}
                  </div>
                ) : null}
              </header>
            ) : null}

            <div className="receipt-print__title-strip">
              PAYMENT RECEIPT
            </div>

            <div className="receipt-print__meta-row">
              <div className="receipt-print__meta-block">
                <span className="receipt-print__label">Receipt Number</span>
                <strong className="receipt-print__meta-value receipt-print__mono">
                  {receipt.receiptNumber}
                </strong>
              </div>
              <div className="receipt-print__meta-block receipt-print__meta-block--right">
                <span className="receipt-print__label">Receipt Date</span>
                <strong className="receipt-print__meta-value">
                  {receipt.receiptDate}
                </strong>
              </div>
            </div>

            <hr className="receipt-print__divider" />

            <section className="receipt-print__party-section" aria-label="Customer and invoice details">
              <span className="receipt-print__eyebrow">RECEIVED FROM</span>
              <div className="receipt-print__customer-name">{receipt.customerName}</div>

              <div className="receipt-print__invoice-meta">
                <div className="receipt-print__invoice-meta-row">
                  <span className="receipt-print__invoice-meta-label">Against Invoice:</span>
                  <span className="receipt-print__invoice-meta-value receipt-print__mono">
                    {receipt.invoiceNumber}
                  </span>
                </div>
                <div className="receipt-print__invoice-meta-row">
                  <span className="receipt-print__invoice-meta-label">Invoice Date:</span>
                  <span className="receipt-print__invoice-meta-value">
                    {receipt.invoiceDate}
                  </span>
                </div>
              </div>
            </section>

            <table className="receipt-print__table" aria-label="Financial summary">
              <thead>
                <tr>
                  <th scope="col">Particulars</th>
                  <th scope="col" className="receipt-print__text-right">
                    Amount (&#8377;)
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td>Invoice Total</td>
                  <td className="receipt-print__text-right receipt-print__mono">
                    {receipt.invoiceTotalFormatted}
                  </td>
                </tr>
                <tr>
                  <td>Previous Payments</td>
                  <td className="receipt-print__text-right receipt-print__mono">
                    {receipt.previousPaymentsFormatted}
                  </td>
                </tr>
                <tr className="receipt-print__row--strong">
                  <td>Current Payment</td>
                  <td className="receipt-print__text-right receipt-print__mono">
                    {receipt.currentPaymentFormatted}
                  </td>
                </tr>
                <tr className="receipt-print__row--strong">
                  <td>Balance After Payment</td>
                  <td className="receipt-print__text-right receipt-print__mono">
                    {receipt.balanceAfterPaymentFormatted}
                  </td>
                </tr>
              </tbody>
            </table>

            <div className="receipt-print__total-box">
              <span className="receipt-print__total-label">Total Received</span>
              <strong className="receipt-print__total-amount receipt-print__mono">
                {receipt.currentPaymentFormatted}
              </strong>
            </div>

            {receipt.amountInWords ? (
              <div className="receipt-print__words-block">
                <span className="receipt-print__label">Amount in Words</span>
                <p className="receipt-print__words-value">{receipt.amountInWords}</p>
              </div>
            ) : null}

            <hr className="receipt-print__divider" />

            <section className="receipt-print__payment-grid" aria-label="Payment information">
              <div className="receipt-print__info-cell">
                <span className="receipt-print__label">Payment Mode</span>
                <span className="receipt-print__info-value">{receipt.paymentMethod}</span>
              </div>
              <div className="receipt-print__info-cell">
                <span className="receipt-print__label">Reference Number</span>
                <span className="receipt-print__info-value receipt-print__mono">
                  {receipt.referenceNumber}
                </span>
              </div>
              <div className="receipt-print__info-cell">
                <span className="receipt-print__label">Payment Status</span>
                <span className="receipt-print__info-value">{receipt.paymentStatus}</span>
              </div>
              <div className="receipt-print__info-cell">
                <span className="receipt-print__label">Invoice Status</span>
                <span className="receipt-print__info-value">{receipt.invoiceStatus}</span>
              </div>
            </section>

            <div className="receipt-print__signatory">
              <span className="receipt-print__thanks">Received with thanks.</span>
              <div className="receipt-print__signature-block">
                <div className="receipt-print__signature-line" />
                <span className="receipt-print__signature-label">Authorized Signatory</span>
              </div>
            </div>
          </div>

          <footer className="receipt-print__footer">
            {receipt.businessName ? (
              <p className="receipt-print__footer-brand">Generated by {receipt.businessName}</p>
            ) : null}
            <p className="receipt-print__footer-note">
              This is a computer-generated payment receipt.
            </p>
          </footer>
        </section>
      ))}
    </div>
  )
}
