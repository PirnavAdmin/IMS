import { CheckCircle2, Eye, RotateCcw, Search, Wallet } from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { StatusBadge } from '../../../../components/erp'
import { formatCurrency, formatDate, toDateInputValue } from '../../../../utils/helpers'
import { getPaymentStatusMeta, isEffectivePayment } from '../customerDetailsUtils'
import './CustomerPayments.css'

const PAGE_SIZE = 10

export default function CustomerPayments({
  payments = [],
  loading,
  error,
  onRetry,
  onViewPayment,
}) {
  const [searchTerm, setSearchTerm] = useState('')
  const [methodFilter, setMethodFilter] = useState('all')
  const [statusFilter, setStatusFilter] = useState('all')
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [currentPage, setCurrentPage] = useState(1)

  const methodOptions = useMemo(() => {
    const methods = Array.from(
      new Set(payments.map((p) => String(p.paymentMethod || '').trim()).filter(Boolean)),
    )
    return ['all', ...methods]
  }, [payments])

  const summary = useMemo(() => {
    const effective = payments.filter(isEffectivePayment)
    const totalReceived = effective.reduce((sum, p) => sum + Number(p.amount || 0), 0)
    const latest = payments[0]?.paymentDate || payments[0]?.createdAt || null

    return {
      totalReceived,
      transactionCount: payments.length,
      latestDate: latest ? formatDate(latest) : '-',
    }
  }, [payments])

  const filteredPayments = useMemo(() => {
    const query = searchTerm.trim().toLowerCase()
    return payments.filter((payment) => {
      if (query) {
        const receiptNum = String(payment.paymentNumber || '').toLowerCase()
        const invoiceNum = String(payment.invoiceNumber || '').toLowerCase()
        if (!receiptNum.includes(query) && !invoiceNum.includes(query)) return false
      }

      if (methodFilter !== 'all' && String(payment.paymentMethod || '').trim() !== methodFilter) {
        return false
      }

      const { key } = getPaymentStatusMeta(payment)
      if (statusFilter !== 'all' && key !== statusFilter) return false

      const payDate = toDateInputValue(payment.paymentDate || payment.createdAt)
      if (fromDate && (!payDate || payDate < fromDate)) return false
      if (toDate && (!payDate || payDate > toDate)) return false

      return true
    })
  }, [fromDate, methodFilter, payments, searchTerm, statusFilter, toDate])

  useEffect(() => {
    setCurrentPage(1)
  }, [searchTerm, methodFilter, statusFilter, fromDate, toDate, payments])

  const totalPages = Math.max(1, Math.ceil(filteredPayments.length / PAGE_SIZE))
  const safePage = Math.min(currentPage, totalPages)
  const paginatedPayments = filteredPayments.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)
  const hasFilters = Boolean(searchTerm.trim() || methodFilter !== 'all' || statusFilter !== 'all' || fromDate || toDate)

  function handleClearFilters() {
    setSearchTerm('')
    setMethodFilter('all')
    setStatusFilter('all')
    setFromDate('')
    setToDate('')
  }

  return (
    <div className="c360-payments">
      <div className="c360-payment-stats">
        <div className="c360-mini-stat">
          <span>Total Payments Received</span>
          <strong className="c360-text-emerald">
            {error ? '—' : formatCurrency(summary.totalReceived)}
          </strong>
        </div>
        <div className="c360-mini-stat">
          <span>Total Payment Transactions</span>
          <strong>{error ? '—' : summary.transactionCount}</strong>
        </div>
        <div className="c360-mini-stat">
          <span>Latest Payment Date</span>
          <strong>{error ? '—' : summary.latestDate}</strong>
        </div>
      </div>

      <section className="c360-card" aria-label="Customer payment history">
        <div className="c360-toolbar">
          <div className="c360-search-field">
            <Search size={15} aria-hidden="true" />
            <input
              type="search"
              value={searchTerm}
              onChange={(event) => setSearchTerm(event.target.value)}
              placeholder="Search by receipt or invoice number..."
              aria-label="Search payments by receipt or invoice number"
            />
          </div>

          <div className="c360-filter-group">
            <select
              value={methodFilter}
              onChange={(event) => setMethodFilter(event.target.value)}
              aria-label="Filter by payment method"
              className="c360-select"
            >
              {methodOptions.map((method) => (
                <option key={method} value={method}>
                  {method === 'all' ? 'All Methods' : method}
                </option>
              ))}
            </select>

            <select
              value={statusFilter}
              onChange={(event) => setStatusFilter(event.target.value)}
              aria-label="Filter by payment status"
              className="c360-select"
            >
              <option value="all">All Statuses</option>
              <option value="success">Success</option>
              <option value="pending">Pending</option>
              <option value="cancelled">Cancelled</option>
              <option value="failed">Failed</option>
              <option value="reversed">Reversed</option>
            </select>

            <input
              type="date"
              value={fromDate}
              onChange={(event) => setFromDate(event.target.value)}
              aria-label="Payment from date"
              className="c360-date-input"
            />

            <input
              type="date"
              value={toDate}
              onChange={(event) => setToDate(event.target.value)}
              aria-label="Payment to date"
              className="c360-date-input"
            />

            {hasFilters ? (
              <button
                type="button"
                className="c360-btn c360-btn--ghost c360-btn--sm"
                onClick={handleClearFilters}
              >
                <RotateCcw size={14} />
                <span>Clear Filters</span>
              </button>
            ) : null}
          </div>
        </div>

        {loading ? (
          <div className="c360-table-skeleton">
            {Array.from({ length: 5 }).map((_, idx) => (
              <div key={idx} className="c360-skeleton c360-skeleton--row" />
            ))}
          </div>
        ) : error ? (
          <div className="c360-inline-state c360-inline-state--error">
            <span>{error}</span>
            <button type="button" className="c360-btn c360-btn--ghost" onClick={onRetry}>
              Retry
            </button>
          </div>
        ) : filteredPayments.length === 0 ? (
          <div className="c360-inline-state">
            <Wallet size={20} />
            <span>
              {hasFilters ? 'No records match your selected filters.' : 'No payments recorded for this customer.'}
            </span>
          </div>
        ) : (
          <>
            <div className="c360-table-wrap">
              <table className="c360-table">
                <thead>
                  <tr>
                    <th scope="col">Receipt Number</th>
                    <th scope="col">Payment Date</th>
                    <th scope="col">Invoice Number</th>
                    <th scope="col">Payment Method</th>
                    <th scope="col">Reference Number</th>
                    <th scope="col" className="is-right">Amount</th>
                    <th scope="col">Status</th>
                    <th scope="col" className="is-right">Action</th>
                  </tr>
                </thead>
                <tbody>
                  {paginatedPayments.map((payment) => {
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
                        <td className="c360-mono">{payment.referenceNumber || 'Not provided'}</td>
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

            {totalPages > 1 ? (
              <div className="c360-pagination">
                <span className="c360-pagination__info">
                  Showing {(safePage - 1) * PAGE_SIZE + 1}–{Math.min(safePage * PAGE_SIZE, filteredPayments.length)} of {filteredPayments.length}
                </span>
                <div className="c360-pagination__controls">
                  <button
                    type="button"
                    className="c360-btn c360-btn--ghost c360-btn--sm"
                    disabled={safePage <= 1}
                    onClick={() => setCurrentPage((page) => Math.max(1, page - 1))}
                  >
                    Previous
                  </button>
                  <span className="c360-pagination__page">
                    Page {safePage} of {totalPages}
                  </span>
                  <button
                    type="button"
                    className="c360-btn c360-btn--ghost c360-btn--sm"
                    disabled={safePage >= totalPages}
                    onClick={() => setCurrentPage((page) => Math.min(totalPages, page + 1))}
                  >
                    Next
                  </button>
                </div>
              </div>
            ) : null}
          </>
        )}
      </section>
    </div>
  )
}
