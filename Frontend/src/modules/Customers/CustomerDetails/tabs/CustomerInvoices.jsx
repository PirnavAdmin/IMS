import { Eye, FileText, RotateCcw, Search } from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { StatusBadge } from '../../../../components/erp'
import { formatCurrency, formatDate, toDateInputValue } from '../../../../utils/helpers'
import { getInvoiceStatusMeta } from '../customerDetailsUtils'
import './CustomerInvoices.css'

const PAGE_SIZE = 10

export default function CustomerInvoices({
  invoices = [],
  loading,
  error,
  onRetry,
  onViewInvoice,
}) {
  const [searchTerm, setSearchTerm] = useState('')
  const [statusFilter, setStatusFilter] = useState('all')
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [currentPage, setCurrentPage] = useState(1)

  const summary = useMemo(() => {
    let paid = 0
    let partial = 0
    let unpaid = 0
    let overdue = 0

    invoices.forEach((inv) => {
      const { key } = getInvoiceStatusMeta(inv)
      if (key === 'paid') paid += 1
      else if (key === 'partial') partial += 1
      else if (key === 'overdue') overdue += 1
      else if (key === 'unpaid') unpaid += 1
    })

    return {
      total: invoices.length,
      paid,
      partial,
      unpaid,
      overdue,
    }
  }, [invoices])

  const filteredInvoices = useMemo(() => {
    const query = searchTerm.trim().toLowerCase()
    return invoices.filter((inv) => {
      if (query) {
        const invNum = String(inv.invoiceNumber || '').toLowerCase()
        if (!invNum.includes(query)) return false
      }

      const { key } = getInvoiceStatusMeta(inv)
      if (statusFilter !== 'all' && key !== statusFilter) return false

      const invDate = toDateInputValue(inv.invoiceDate || inv.createdAt)
      if (fromDate && (!invDate || invDate < fromDate)) return false
      if (toDate && (!invDate || invDate > toDate)) return false

      return true
    })
  }, [fromDate, invoices, searchTerm, statusFilter, toDate])

  useEffect(() => {
    setCurrentPage(1)
  }, [searchTerm, statusFilter, fromDate, toDate, invoices])

  const totalPages = Math.max(1, Math.ceil(filteredInvoices.length / PAGE_SIZE))
  const safePage = Math.min(currentPage, totalPages)
  const paginatedInvoices = filteredInvoices.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)
  const hasFilters = Boolean(searchTerm.trim() || statusFilter !== 'all' || fromDate || toDate)

  function handleClearFilters() {
    setSearchTerm('')
    setStatusFilter('all')
    setFromDate('')
    setToDate('')
  }

  return (
    <div className="c360-invoices">
      <div className="c360-mini-stats">
        <div className="c360-mini-stat">
          <span>Total Invoices</span>
          <strong>{summary.total}</strong>
        </div>
        <div className="c360-mini-stat">
          <span>Fully Paid</span>
          <strong className="c360-text-emerald">{summary.paid}</strong>
        </div>
        <div className="c360-mini-stat">
          <span>Partially Paid</span>
          <strong className="c360-text-amber">{summary.partial}</strong>
        </div>
        <div className="c360-mini-stat">
          <span>Unpaid</span>
          <strong className="c360-text-red">{summary.unpaid}</strong>
        </div>
        <div className="c360-mini-stat">
          <span>Overdue</span>
          <strong className="c360-text-red">{summary.overdue}</strong>
        </div>
      </div>

      <section className="c360-card" aria-label="Customer invoices list">
        <div className="c360-toolbar">
          <div className="c360-search-field">
            <Search size={15} aria-hidden="true" />
            <input
              type="search"
              value={searchTerm}
              onChange={(event) => setSearchTerm(event.target.value)}
              placeholder="Search by invoice number..."
              aria-label="Search invoices by invoice number"
            />
          </div>

          <div className="c360-filter-group">
            <select
              value={statusFilter}
              onChange={(event) => setStatusFilter(event.target.value)}
              aria-label="Filter by invoice status"
              className="c360-select"
            >
              <option value="all">All Statuses</option>
              <option value="paid">Paid</option>
              <option value="partial">Partial</option>
              <option value="unpaid">Unpaid</option>
              <option value="overdue">Overdue</option>
            </select>

            <input
              type="date"
              value={fromDate}
              onChange={(event) => setFromDate(event.target.value)}
              aria-label="Invoice from date"
              className="c360-date-input"
            />

            <input
              type="date"
              value={toDate}
              onChange={(event) => setToDate(event.target.value)}
              aria-label="Invoice to date"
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
        ) : filteredInvoices.length === 0 ? (
          <div className="c360-inline-state">
            <FileText size={20} />
            <span>
              {hasFilters ? 'No records match your selected filters.' : 'No invoices found for this customer.'}
            </span>
          </div>
        ) : (
          <>
            <div className="c360-table-wrap">
              <table className="c360-table">
                <thead>
                  <tr>
                    <th scope="col">Invoice Number</th>
                    <th scope="col">Invoice Date</th>
                    <th scope="col">Due Date</th>
                    <th scope="col" className="is-right">Invoice Amount</th>
                    <th scope="col" className="is-right">Paid Amount</th>
                    <th scope="col" className="is-right">Balance Due</th>
                    <th scope="col">Status</th>
                    <th scope="col" className="is-right">Action</th>
                  </tr>
                </thead>
                <tbody>
                  {paginatedInvoices.map((invoice) => {
                    const statusMeta = getInvoiceStatusMeta(invoice)
                    const balanceDue = Number(invoice.adjustedOutstanding ?? invoice.balanceAmount ?? 0)
                    return (
                      <tr key={invoice.invoiceId || invoice.id || invoice.invoiceNumber}>
                        <td className="c360-table__primary">{invoice.invoiceNumber || '-'}</td>
                        <td>{formatDate(invoice.invoiceDate)}</td>
                        <td>{formatDate(invoice.dueDate)}</td>
                        <td className="is-right c360-mono">{formatCurrency(invoice.totalAmount || 0)}</td>
                        <td className="is-right c360-mono c360-text-emerald">
                          {formatCurrency(invoice.paidAmount || 0)}
                        </td>
                        <td className="is-right c360-mono c360-text-amber">
                          {formatCurrency(balanceDue)}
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

            {totalPages > 1 ? (
              <div className="c360-pagination">
                <span className="c360-pagination__info">
                  Showing {(safePage - 1) * PAGE_SIZE + 1}–{Math.min(safePage * PAGE_SIZE, filteredInvoices.length)} of {filteredInvoices.length}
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
