import { ArrowRight, CheckCircle2, Eye, FileText } from 'lucide-react'
import { StatusBadge } from '../../../../components/erp'
import { formatCurrency, formatDate } from '../../../../utils/helpers'
import { getInvoiceStatusMeta, getPaymentStatusMeta } from '../customerDetailsUtils'
import './CustomerOverview.css'

export default function CustomerOverview({
  invoices = [],
  payments = [],
  invoicesLoading,
  paymentsLoading,
  invoicesError,
  paymentsError,
  onRetry,
  onSwitchTab,
  onViewInvoice,
  onViewPayment,
}) {
  const recentInvoices = invoices.slice(0, 5)
  const recentPayments = payments.slice(0, 5)

  return (
    <div className="c360-overview">
      <section className="c360-card c360-recent-section" aria-label="Recent invoices">
        <div className="c360-card__header c360-card__header--between">
          <div>
            <h2 className="c360-card__title">Recent Invoices</h2>
          </div>
          <button
            type="button"
            className="c360-link-btn"
            onClick={() => onSwitchTab('invoices')}
          >
            <span>View All Invoices</span>
            <ArrowRight size={15} />
          </button>
        </div>

        {invoicesLoading ? (
          <div className="c360-table-skeleton">
            {Array.from({ length: 3 }).map((_, idx) => (
              <div key={idx} className="c360-skeleton c360-skeleton--row" />
            ))}
          </div>
        ) : invoicesError ? (
          <div className="c360-inline-state c360-inline-state--error">
            <span>{invoicesError}</span>
            <button type="button" className="c360-btn c360-btn--ghost" onClick={onRetry}>
              Retry
            </button>
          </div>
        ) : recentInvoices.length === 0 ? (
          <div className="c360-inline-state">
            <FileText size={20} />
            <span>No invoices found for this customer.</span>
          </div>
        ) : (
          <div className="c360-table-wrap">
            <table className="c360-table">
              <thead>
                <tr>
                  <th scope="col">Invoice Number</th>
                  <th scope="col">Invoice Date</th>
                  <th scope="col" className="is-right">Invoice Amount</th>
                  <th scope="col" className="is-right">Paid Amount</th>
                  <th scope="col" className="is-right">Outstanding Amount</th>
                  <th scope="col">Status</th>
                  <th scope="col" className="is-right">Action</th>
                </tr>
              </thead>
              <tbody>
                {recentInvoices.map((invoice) => {
                  const statusMeta = getInvoiceStatusMeta(invoice)
                  const outstanding = Number(invoice.adjustedOutstanding ?? invoice.balanceAmount ?? 0)
                  return (
                    <tr key={invoice.invoiceId || invoice.id || invoice.invoiceNumber}>
                      <td className="c360-table__primary">{invoice.invoiceNumber || '-'}</td>
                      <td>{formatDate(invoice.invoiceDate)}</td>
                      <td className="is-right c360-mono">{formatCurrency(invoice.totalAmount || 0)}</td>
                      <td className="is-right c360-mono c360-text-emerald">
                        {formatCurrency(invoice.paidAmount || 0)}
                      </td>
                      <td className="is-right c360-mono c360-text-amber">
                        {formatCurrency(outstanding)}
                      </td>
                      <td>
                        <StatusBadge type={statusMeta.badgeType} status={statusMeta.label}>
                          {statusMeta.label}
                        </StatusBadge>
                      </td>
                      <td className="is-right">
                        <button
                          type="button"
                          className="c360-action-btn"
                          onClick={() => onViewInvoice(invoice)}
                        >
                          <Eye size={14} />
                          <span>View</span>
                        </button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>

      <section className="c360-card c360-recent-section" aria-label="Recent payments">
        <div className="c360-card__header c360-card__header--between">
          <div>
            <h2 className="c360-card__title">Recent Payments</h2>
          </div>
          <button
            type="button"
            className="c360-link-btn"
            onClick={() => onSwitchTab('payments')}
          >
            <span>View All Payments</span>
            <ArrowRight size={15} />
          </button>
        </div>

        {paymentsLoading ? (
          <div className="c360-table-skeleton">
            {Array.from({ length: 3 }).map((_, idx) => (
              <div key={idx} className="c360-skeleton c360-skeleton--row" />
            ))}
          </div>
        ) : paymentsError ? (
          <div className="c360-inline-state c360-inline-state--error">
            <span>{paymentsError}</span>
            <button type="button" className="c360-btn c360-btn--ghost" onClick={onRetry}>
              Retry
            </button>
          </div>
        ) : recentPayments.length === 0 ? (
          <div className="c360-inline-state">
            <CheckCircle2 size={20} />
            <span>No payments recorded for this customer.</span>
          </div>
        ) : (
          <div className="c360-table-wrap">
            <table className="c360-table">
              <thead>
                <tr>
                  <th scope="col">Receipt Number</th>
                  <th scope="col">Payment Date</th>
                  <th scope="col">Invoice Number</th>
                  <th scope="col">Payment Method</th>
                  <th scope="col" className="is-right">Amount Received</th>
                  <th scope="col">Status</th>
                  <th scope="col" className="is-right">Action</th>
                </tr>
              </thead>
              <tbody>
                {recentPayments.map((payment) => {
                  const statusMeta = getPaymentStatusMeta(payment)
                  const isSuccess = statusMeta.key === 'success'
                  return (
                    <tr key={payment.paymentId || payment.id || payment.paymentNumber}>
                      <td>
                        <div className="c360-receipt-cell">
                          <span className="c360-payment-icon" aria-hidden="true">
                            <CheckCircle2 size={14} />
                          </span>
                          <span className="c360-table__primary">{payment.paymentNumber || '-'}</span>
                        </div>
                      </td>
                      <td>{formatDate(payment.paymentDate)}</td>
                      <td>{payment.invoiceNumber || 'Not linked'}</td>
                      <td>{payment.paymentMethod || 'Not provided'}</td>
                      <td className={`is-right c360-mono ${isSuccess ? 'c360-text-emerald c360-font-semibold' : ''}`.trim()}>
                        {formatCurrency(payment.amount || 0)}
                      </td>
                      <td>
                        <StatusBadge type={statusMeta.badgeType} status={statusMeta.label}>
                          {statusMeta.label}
                        </StatusBadge>
                      </td>
                      <td className="is-right">
                        <button
                          type="button"
                          className="c360-action-btn"
                          onClick={() => onViewPayment(payment)}
                        >
                          <Eye size={14} />
                          <span>View</span>
                        </button>
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  )
}
