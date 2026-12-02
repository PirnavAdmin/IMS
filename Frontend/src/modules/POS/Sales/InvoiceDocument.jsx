import { formatDate } from '../../../utils/helpers'
import { formatInvoiceCurrency, numberToWordsINR } from './invoiceDocumentModel'
import './InvoiceDocument.css'

function hasText(value) {
  return String(value ?? '').trim() !== ''
}

function CompanyLogo({ company }) {
  if (company.logoUrl) {
    return (
      <img
        className="invoice-document__logo"
        src={company.logoUrl}
        alt={`${company.name || 'Company'} logo`}
      />
    )
  }
  return null
}

function SummaryRow({ label, value, strong = false, negative = false, className = '' }) {
  return (
    <div
      className={`invoice-document__summary-row${strong ? ' invoice-document__summary-row--strong' : ''}${className ? ` ${className}` : ''}`}
    >
      <span className="invoice-document__summary-label">{label}</span>
      <span className="invoice-document__summary-value">
        {negative && value > 0 ? '- ' : ''}
        {formatInvoiceCurrency(value)}
      </span>
    </div>
  )
}

function RateAmount({ rate, amount }) {
  const showRate = Number(rate) > 0
  const showAmount = Number(amount) > 0

  if (!showAmount && !showRate) {
    return <span className="invoice-document__dash">-</span>
  }

  return (
    <div className="invoice-document__rate-cell">
      <span className="invoice-document__rate-amount">{formatInvoiceCurrency(amount)}</span>
      {showRate ? <small className="invoice-document__rate-pct">({Number(rate).toLocaleString('en-IN')}%)</small> : null}
    </div>
  )
}

export default function InvoiceDocument({ model, printRoot = false }) {
  const { company, customer, summary } = model
  const isProforma = model.invoiceType === 'PROFORMA'
  const hasCompanyContact = company.ownerName || company.address || company.gstNumber || company.phone || company.email
  const hasTerms = (model.terms && model.terms.length > 0) || model.notes

  const wordsAmount = isProforma
    ? summary.grandTotal
    : ((Number(summary.paidAmount) > 0 && Number(summary.balanceAmount) > 0)
      ? summary.balanceAmount
      : summary.grandTotal)
  const wordsText = numberToWordsINR(wordsAmount)

  const statusText = (model.paymentStatus || 'UNPAID').toUpperCase()
  const statusClass = statusText.toLowerCase().replace(/\s+/g, '-')
  const isPartiallyPaid = statusText.includes('PARTIAL')
  const isPaid = statusText.includes('PAID') && !isPartiallyPaid && !statusText.includes('UNPAID')

  const statusBorder = isPaid ? '#bbf7d0' : isPartiallyPaid ? '#fed7aa' : '#fecaca'
  const statusBg = isPaid ? '#f0fdf4' : isPartiallyPaid ? '#fff7ed' : '#fef2f2'
  const statusColor = isPaid ? '#16a34a' : isPartiallyPaid ? '#ea580c' : '#dc2626'

  return (
    <article
      className={`invoice-document${printRoot ? ' invoice-document--print-root' : ''}${isProforma ? ' invoice-document--proforma' : ''}`}
      aria-label={isProforma ? 'Proforma Invoice' : `Invoice ${model.invoiceNumber}`}
    >
      {/* 1. HEADER: Business Details (Top-Left) & Invoice Title/Status (Top-Right) */}
      <header className="invoice-document__header">
        <div className="invoice-document__brand">
          <CompanyLogo company={company} />
          {(company.name || hasCompanyContact) ? (
            <div className="invoice-document__business-info">
              {company.name ? <h1 className="invoice-document__business-name">{company.name}</h1> : null}
              {company.ownerName ? (
                <p className="invoice-document__business-line">
                  <span className="invoice-document__field-label">Owner:</span> {company.ownerName}
                </p>
              ) : null}
              {company.phone ? (
                <p className="invoice-document__business-line">
                  <span className="invoice-document__field-label">Mobile:</span> {company.phone}
                </p>
              ) : null}
              {company.email ? (
                <p className="invoice-document__business-line">
                  <span className="invoice-document__field-label">Email:</span> {company.email}
                </p>
              ) : null}
              {company.address ? (
                <p className="invoice-document__business-line invoice-document__multiline">
                  {company.address}
                </p>
              ) : null}
              {company.gstNumber ? (
                <p className="invoice-document__business-line invoice-document__business-gst">
                  <span className="invoice-document__field-label">GSTIN:</span> {company.gstNumber}
                </p>
              ) : null}
            </div>
          ) : null}
        </div>

        <div className="invoice-document__title-block" style={{ textAlign: 'right', marginLeft: 'auto', flexShrink: 0, display: 'block' }}>
          <div
            className="invoice-document__title"
            style={{
              margin: '0 0 8px 0',
              padding: 0,
              fontSize: '22px',
              fontWeight: 800,
              letterSpacing: '0.06em',
              lineHeight: 1.2,
              textTransform: 'uppercase',
              color: '#0f172a',
              textAlign: 'right',
            }}
          >
            {isProforma ? 'PROFORMA INVOICE' : 'INVOICE'}
          </div>
          {!isProforma ? (
            <div className="invoice-document__status-wrap" style={{ margin: 0, padding: 0, textAlign: 'right' }}>
              <span
                className={`invoice-document__status invoice-document__status--${statusClass}`}
                style={{
                  display: 'inline-block',
                  padding: '3px 12px 3.5px 12px',
                  lineHeight: 1,
                  borderRadius: '9999px',
                  border: `1px solid ${statusBorder}`,
                  backgroundColor: statusBg,
                  color: statusColor,
                  fontSize: '9.5px',
                  fontWeight: 750,
                  letterSpacing: '0.05em',
                  textTransform: 'uppercase',
                  whiteSpace: 'nowrap',
                  textAlign: 'center',
                  boxSizing: 'border-box',
                  verticalAlign: 'middle',
                }}
              >
                {statusText}
              </span>
            </div>
          ) : null}
        </div>
      </header>

      {/* 2. PARTIES & INVOICE DETAILS SECTION */}
      <section className="invoice-document__meta-row" aria-label="Customer and invoice information">
        {/* Bill To Section (Customer Details) */}
        <div className="invoice-document__bill-to-card">
          <h3 className="invoice-document__section-heading">BILL TO</h3>
          <div className="invoice-document__bill-to-content">
            <p className="invoice-document__customer-name">
              {customer.name || customer.companyName || 'Valued Customer'}
            </p>
            {customer.phone ? (
              <p className="invoice-document__customer-line">
                <span className="invoice-document__field-label">Mobile:</span> {customer.phone}
              </p>
            ) : null}
            {customer.email ? (
              <p className="invoice-document__customer-line">
                <span className="invoice-document__field-label">Email:</span> {customer.email}
              </p>
            ) : null}
            {customer.billingAddress ? (
              <p className="invoice-document__customer-line invoice-document__multiline invoice-document__customer-address">
                {customer.billingAddress}
              </p>
            ) : null}
            {customer.gstNumber ? (
              <p className="invoice-document__customer-line">
                <span className="invoice-document__field-label">GSTIN:</span> {customer.gstNumber}
              </p>
            ) : null}
          </div>
        </div>

        {/* Invoice Information Section */}
        <div className="invoice-document__info-card">
          <h3 className="invoice-document__section-heading">{isProforma ? 'PROFORMA DETAILS' : 'INVOICE DETAILS'}</h3>
          <div className="invoice-document__info-list">
            {!isProforma && model.invoiceNumber ? (
              <div className="invoice-document__info-item">
                <span className="invoice-document__info-label">Invoice Number</span>
                <strong className="invoice-document__info-value">{model.invoiceNumber}</strong>
              </div>
            ) : null}
            {model.invoiceDate ? (
              <div className="invoice-document__info-item">
                <span className="invoice-document__info-label">Invoice Date</span>
                <strong className="invoice-document__info-value">{formatDate(model.invoiceDate)}</strong>
              </div>
            ) : null}
            {!isProforma && model.dueDate ? (
              <div className="invoice-document__info-item">
                <span className="invoice-document__info-label">Due Date</span>
                <strong className="invoice-document__info-value">{formatDate(model.dueDate)}</strong>
              </div>
            ) : null}
            {!isProforma && model.paymentTerms ? (
              <div className="invoice-document__info-item">
                <span className="invoice-document__info-label">Payment Terms</span>
                <span className="invoice-document__info-value">{model.paymentTerms}</span>
              </div>
            ) : null}
          </div>
        </div>
      </section>

      {/* 3. PRODUCT TABLE */}
      <div className="invoice-document__items-wrap">
        <table className="invoice-document__items">
          <colgroup>
            <col className="invoice-document__col-serial" />
            <col className="invoice-document__col-product" />
            <col className="invoice-document__col-sku" />
            <col className="invoice-document__col-quantity" />
            <col className="invoice-document__col-unit" />
            <col className="invoice-document__col-price" />
            <col className="invoice-document__col-discount" />
            <col className="invoice-document__col-tax" />
            <col className="invoice-document__col-total" />
          </colgroup>
          <thead>
            <tr>
              <th className="invoice-document__center">S.NO.</th>
              <th>PRODUCT NAME</th>
              <th>SKU</th>
              <th className="invoice-document__center">QUANTITY</th>
              <th className="invoice-document__center">UNIT</th>
              <th className="invoice-document__numeric">UNIT PRICE</th>
              <th className="invoice-document__numeric">DISCOUNT</th>
              <th className="invoice-document__numeric">TAX / GST</th>
              <th className="invoice-document__numeric">TOTAL</th>
            </tr>
          </thead>
          <tbody>
            {model.items.map((item) => (
              <tr key={item.id}>
                <td className="invoice-document__center invoice-document__cell-serial">{item.serialNumber}</td>
                <td className="invoice-document__product-name">{item.productName || '-'}</td>
                <td className="invoice-document__product-sku">{item.sku || '-'}</td>
                <td className="invoice-document__center invoice-document__cell-qty">
                  {item.quantity.toLocaleString('en-IN')}
                </td>
                <td className="invoice-document__center invoice-document__cell-unit">{item.unit || '-'}</td>
                <td className="invoice-document__numeric invoice-document__cell-price">
                  {formatInvoiceCurrency(item.unitPrice)}
                </td>
                <td className="invoice-document__numeric invoice-document__cell-discount">
                  <RateAmount rate={item.discountPercent} amount={item.discountAmount} />
                </td>
                <td className="invoice-document__numeric invoice-document__cell-tax">
                  <RateAmount rate={item.taxPercent} amount={item.taxAmount} />
                </td>
                <td className="invoice-document__numeric invoice-document__line-total">
                  {formatInvoiceCurrency(item.total)}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* 4. CLOSING AREA: Summary + Inline Amount in Words & Notes/Signature */}
      <div className="invoice-document__closing">
        <div className="invoice-document__closing-summary-row">
          <div className="invoice-document__closing-words-spacer" aria-hidden="true" />
          <section className="invoice-document__summary" aria-label="Invoice totals">
            <SummaryRow label="Subtotal" value={summary.subtotal} />
            {summary.discount > 0 ? (
              <SummaryRow label="Discount" value={summary.discount} negative />
            ) : null}
            <SummaryRow label={isProforma ? 'Estimated Tax / GST' : 'Tax / GST'} value={summary.tax} />
            {summary.additionalCharges?.map((charge) => (
              <SummaryRow key={charge.key} label={charge.label} value={charge.amount} />
            ))}
            <div className="invoice-document__summary-row invoice-document__summary-row--grand-total">
              {isProforma ? (
                <span className="invoice-document__inline-words">{wordsText}</span>
              ) : null}
              <span>Grand Total</span>
              <span className="invoice-document__grand-total-amount">
                {formatInvoiceCurrency(summary.grandTotal)}
              </span>
            </div>
            {!isProforma ? (
              <>
                <SummaryRow label="Amount Paid" value={summary.paidAmount} />
                <div className="invoice-document__summary-row invoice-document__summary-row--balance">
                  <span className="invoice-document__inline-words">{wordsText}</span>
                  <span>Balance Due</span>
                  <span className={summary.balanceAmount > 0 ? 'invoice-document__balance--due' : 'invoice-document__balance--cleared'}>
                    {formatInvoiceCurrency(summary.balanceAmount)}
                  </span>
                </div>
              </>
            ) : null}
          </section>
        </div>

        <div className="invoice-document__closing-footer">
          <div className="invoice-document__closing-left">
            {hasTerms ? (
              <div className="invoice-document__terms-card">
                {model.notes ? (
                  <div className="invoice-document__note-item">
                    <span className="invoice-document__terms-label">Notes:</span>
                    <p className="invoice-document__multiline">{model.notes}</p>
                  </div>
                ) : null}
                {model.terms && model.terms.length > 0 ? (
                  <div className="invoice-document__terms-item">
                    <span className="invoice-document__terms-label">Terms and Conditions:</span>
                    <ol>
                      {model.terms.map((term, index) => (
                        <li key={`${term}-${index}`}>{term}</li>
                      ))}
                    </ol>
                  </div>
                ) : null}
              </div>
            ) : null}
          </div>

          <section className="invoice-document__signature" aria-label="Authorized signature">
            {model.signatureUrl ? (
              <img src={model.signatureUrl} alt="Authorized signature" className="invoice-document__signature-img" />
            ) : (
              <div className="invoice-document__signature-space" aria-hidden="true" />
            )}
            <div className="invoice-document__signature-line" />
            <strong className="invoice-document__signature-name">{model.authorizedBy || 'Authorized Signatory'}</strong>
            {company.name ? (
              <span className="invoice-document__signature-for">For {company.name}</span>
            ) : null}
          </section>
        </div>

        {isProforma ? (
          <div className="invoice-document__disclaimer" role="note">
            <strong className="invoice-document__disclaimer-title">THIS IS NOT A TAX INVOICE</strong>
            <p className="invoice-document__disclaimer-text">
              This document is issued for estimation purposes only.
            </p>
          </div>
        ) : null}
      </div>
    </article>
  )
}
