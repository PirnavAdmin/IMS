import { useEffect } from 'react'
import { Check, Copy, Download, Printer, ReceiptText, X } from 'lucide-react'
import { StatusBadge } from '../../components/erp'
import { formatCurrency, formatDate } from '../../utils/helpers'
import { formatPersonName } from '../../validators/nameValidator'
import './PaymentReceiptModal.css'

export default function PaymentReceiptModal({
  activePayment,
  invoice,
  invoiceStatusMeta,
  balanceTone,
  metrics,
  progressPercent,
  invoiceProgressPercent,
  invoiceTotal,
  paidAmount,
  timelineTotalCollected,
  hasCurrentOutstanding,
  currentCollected,
  currentOutstanding,
  paymentHistory = [],
  activePaymentRowId,
  getPaymentNumber,
  getRowId,
  invoiceNumber,
  referenceNumber,
  copiedKey,
  onCopy,
  onSelectPayment,
  onOpenInvoice,
  onDownloadReceipt,
  onPrint,
  onClose,
}) {
  useEffect(() => {
    function handleKeyDown(event) {
      if (event.key === 'Escape') {
        onClose()
      }
    }

    document.addEventListener('keydown', handleKeyDown)
    return () => document.removeEventListener('keydown', handleKeyDown)
  }, [onClose])

  if (!activePayment) {
    return null
  }

  const isLinkedInvoice = Boolean(
    invoiceNumber
    && invoiceNumber !== 'Not Linked'
    && invoiceNumber !== 'Not applied',
  )
  const displayedProgressPercent = hasCurrentOutstanding ? invoiceProgressPercent : progressPercent
  const clampedProgressPercent = Math.max(0, Math.min(100, Number(displayedProgressPercent || 0)))
  const customerName = formatPersonName(activePayment.partyName) || 'Customer'
  const paymentMethodText = activePayment.paymentMethod || 'Not Provided'
  const recordedDateText = formatDate(activePayment.createdAt || activePayment.paymentDate)
  const recordedByText = activePayment.createdBy || 'System'
  const notesText = activePayment.notes || 'No Notes Available'

  return (
    <div
      className="receipt-modal"
      role="dialog"
      aria-modal="true"
      aria-labelledby="receipt-modal-title"
    >
      <button
        type="button"
        className="receipt-modal__backdrop"
        aria-label="Close payment receipt"
        onClick={onClose}
      />

      <div className="receipt-modal__panel">
        <header className="receipt-modal__header">
          <div className="receipt-modal__header-left">
            <div className="receipt-modal__icon-box" aria-hidden="true">
              <ReceiptText size={17} />
            </div>
            <h2 id="receipt-modal-title" className="receipt-modal__title">
              Payment Receipt
            </h2>
          </div>

          <button
            type="button"
            className="receipt-modal__close-btn"
            onClick={onClose}
            aria-label="Close payment receipt"
          >
            <X size={16} />
          </button>
        </header>

        <div className="receipt-modal__body">
          <section className="receipt-modal__details" aria-label="Customer and payment information">
            <div className="receipt-modal__detail-grid">
              <div className="receipt-modal__detail-item">
                <span className="receipt-modal__detail-label">Customer Name</span>
                <span className="receipt-modal__detail-value">{customerName}</span>
              </div>

              <div className="receipt-modal__detail-item">
                <span className="receipt-modal__detail-label">Invoice Number</span>
                <div className="receipt-modal__detail-value">
                  {isLinkedInvoice ? (
                    <span className="receipt-modal__inline-actions">
                      <button
                        type="button"
                        className="receipt-modal__invoice-link"
                        onClick={() => onOpenInvoice?.(activePayment, invoice)}
                      >
                        {invoiceNumber}
                      </button>
                      <button
                        type="button"
                        className={`receipt-modal__copy-btn ${copiedKey === 'invoice-number' ? 'is-copied' : ''}`.trim()}
                        onClick={() => onCopy(invoiceNumber, 'invoice-number')}
                        aria-label="Copy invoice number"
                        title={copiedKey === 'invoice-number' ? 'Copied' : 'Copy invoice number'}
                      >
                        {copiedKey === 'invoice-number' ? <Check size={14} /> : <Copy size={14} />}
                      </button>
                    </span>
                  ) : (
                    <span>Not Linked</span>
                  )}
                </div>
              </div>

              <div className="receipt-modal__detail-item">
                <span className="receipt-modal__detail-label">Payment Method</span>
                <span className="receipt-modal__detail-value">{paymentMethodText}</span>
              </div>

              <div className="receipt-modal__detail-item">
                <span className="receipt-modal__detail-label">Reference Number</span>
                <div className="receipt-modal__detail-value">
                  {referenceNumber ? (
                    <span className="receipt-modal__inline-actions">
                      <span>{referenceNumber}</span>
                      <button
                        type="button"
                        className={`receipt-modal__copy-btn ${copiedKey === 'reference-number' ? 'is-copied' : ''}`.trim()}
                        onClick={() => onCopy(referenceNumber, 'reference-number')}
                        aria-label="Copy reference number"
                        title={copiedKey === 'reference-number' ? 'Copied' : 'Copy reference number'}
                      >
                        {copiedKey === 'reference-number' ? <Check size={14} /> : <Copy size={14} />}
                      </button>
                    </span>
                  ) : (
                    <span>Not Provided</span>
                  )}
                </div>
              </div>

              <div className="receipt-modal__detail-item receipt-modal__detail-item--full">
                <span className="receipt-modal__detail-label">Notes</span>
                <span className="receipt-modal__detail-value receipt-modal__notes">
                  {notesText}
                </span>
              </div>
            </div>
          </section>

          <section className="receipt-modal__finance" aria-label="Financial summary">
            <h3 className="receipt-modal__section-title">Financial Summary</h3>

            <div className="receipt-modal__finance-grid">
              <div className="receipt-modal__finance-metric">
                <span className="receipt-modal__finance-label">Invoice Total</span>
                <strong className="receipt-modal__finance-value receipt-modal__finance-value--navy">
                  {formatCurrency(invoiceTotal)}
                </strong>
              </div>

              <div className="receipt-modal__finance-metric">
                <span className="receipt-modal__finance-label">
                  {hasCurrentOutstanding ? 'Total Collected' : 'Collected (As of Receipt)'}
                </span>
                <strong className="receipt-modal__finance-value receipt-modal__finance-value--emerald">
                  {formatCurrency(hasCurrentOutstanding ? currentCollected : paidAmount)}
                </strong>
              </div>

              <div className="receipt-modal__finance-metric">
                <span className="receipt-modal__finance-label">
                  {hasCurrentOutstanding ? 'Current Outstanding Balance' : 'Balance After This Payment'}
                </span>
                <strong className="receipt-modal__finance-value receipt-modal__finance-value--amber">
                  {formatCurrency(hasCurrentOutstanding ? currentOutstanding : metrics.outstandingAfter)}
                </strong>
              </div>
            </div>

            <div className="receipt-modal__progress-block">
              <div
                className="receipt-modal__progress-track"
                role="progressbar"
                aria-valuenow={clampedProgressPercent}
                aria-valuemin={0}
                aria-valuemax={100}
                aria-label={`Invoice collection progress ${clampedProgressPercent}%`}
              >
                <span
                  className={`receipt-modal__progress-fill ${balanceTone === 'overdue' ? 'is-overdue' : ''}`.trim()}
                  style={{ width: `${clampedProgressPercent}%` }}
                />
              </div>

              <div className="receipt-modal__progress-meta">
                <span className="receipt-modal__progress-text">
                  {clampedProgressPercent}% Collected
                </span>
                <StatusBadge type={invoiceStatusMeta.type} icon={invoiceStatusMeta.icon}>
                  {invoiceStatusMeta.label}
                </StatusBadge>
              </div>
            </div>

            <div className="receipt-modal__allocation-strip" aria-label="Receipt allocation breakdown">
              <div className="receipt-modal__allocation-item">
                <span>Previous Payments</span>
                <strong>{formatCurrency(metrics.previousPayments)}</strong>
              </div>
              <div className="receipt-modal__allocation-item">
                <span>Current Payment</span>
                <strong className="is-current">{formatCurrency(activePayment.amount)}</strong>
              </div>
              <div className="receipt-modal__allocation-item">
                <span>Balance After This Payment</span>
                <strong>{formatCurrency(metrics.outstandingAfter)}</strong>
              </div>
            </div>
          </section>

          <section className="receipt-modal__history" aria-label="Payment history">
            <div className="receipt-modal__history-header">
              <div>
                <h3 className="receipt-modal__section-title">Payment History</h3>
                <p className="receipt-modal__history-subtitle">
                  {paymentHistory.length} Payment{paymentHistory.length === 1 ? '' : 's'} Recorded
                </p>
              </div>
              {paymentHistory.length > 0 ? (
                <span className="receipt-modal__history-total">
                  Total Collected: <strong>{formatCurrency(timelineTotalCollected)}</strong>
                </span>
              ) : null}
            </div>

            {paymentHistory.length > 0 ? (
              <div className="receipt-modal__table-wrap">
                <table className="receipt-modal__table">
                  <thead>
                    <tr>
                      <th scope="col">Receipt Number</th>
                      <th scope="col">Payment Date</th>
                      <th scope="col" className="is-right">Amount</th>
                    </tr>
                  </thead>
                  <tbody>
                    {paymentHistory.map((historyPayment) => {
                      const rowId = getRowId(historyPayment)
                      const isCurrent = rowId === activePaymentRowId

                      return (
                        <tr
                          key={rowId}
                          className={isCurrent ? 'is-current' : ''}
                          onClick={() => onSelectPayment(historyPayment)}
                        >
                          <td>
                            <div className="receipt-modal__history-receipt">
                              <button
                                type="button"
                                className="receipt-modal__history-btn"
                                onClick={(event) => {
                                  event.stopPropagation()
                                  onSelectPayment(historyPayment)
                                }}
                                aria-current={isCurrent ? 'true' : undefined}
                              >
                                {getPaymentNumber(historyPayment)}
                              </button>
                              {isCurrent ? (
                                <span className="receipt-modal__current-pill">Current Receipt</span>
                              ) : null}
                            </div>
                          </td>
                          <td>
                            {formatDate(historyPayment.paymentDate || historyPayment.createdAt)}
                          </td>
                          <td className="is-right receipt-modal__history-amount">
                            {formatCurrency(historyPayment.amount)}
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            ) : (
              <div className="receipt-modal__empty">
                No Previous Payments
              </div>
            )}
          </section>
        </div>

        <footer className="receipt-modal__footer">
          <p className="receipt-modal__recorded-by">
            Recorded on {recordedDateText} by {recordedByText}
          </p>

          <div className="receipt-modal__footer-actions">
            <button
              type="button"
              className="receipt-modal__btn receipt-modal__btn--secondary"
              onClick={() => onDownloadReceipt(activePayment)}
              title="Download official payment receipt PDF"
            >
              <Download size={16} />
              <span>Receipt PDF</span>
            </button>
            <button
              type="button"
              className="receipt-modal__btn receipt-modal__btn--primary"
              onClick={() => onPrint([activePayment])}
              title="Print official payment receipt"
            >
              <Printer size={16} />
              <span>Print Receipt</span>
            </button>
          </div>
        </footer>
      </div>
    </div>
  )
}
