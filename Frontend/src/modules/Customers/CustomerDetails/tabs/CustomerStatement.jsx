import { AlertCircle, BookOpenCheck, RotateCcw } from 'lucide-react'
import { useState } from 'react'
import { formatCurrency } from '../../../../utils/helpers'
import { formatPersonName } from '../../../../validators/nameValidator'
import './CustomerStatement.css'

export default function CustomerStatement({ customer }) {
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [appliedPeriod, setAppliedPeriod] = useState({ from: '', to: '' })

  const customerName = formatPersonName(customer?.name) || 'Customer'
  const customerIdText = customer?.customerCode || (customer?.id ? `CUST-${String(customer.id).padStart(4, '0')}` : '-')
  const currentBalance = customer?.outstandingBalance !== undefined && customer?.outstandingBalance !== null
    ? formatCurrency(customer.outstandingBalance)
    : '—'
  const periodLabel = appliedPeriod.from || appliedPeriod.to
    ? `${appliedPeriod.from || 'Beginning'} to ${appliedPeriod.to || 'Present'}`
    : 'Full Account History'

  function handleApply(event) {
    event.preventDefault()
    setAppliedPeriod({ from: fromDate, to: toDate })
  }

  function handleClear() {
    setFromDate('')
    setToDate('')
    setAppliedPeriod({ from: '', to: '' })
  }

  return (
    <div className="c360-statement">
      <section className="c360-card" aria-label="Account statement summary">
        <div className="c360-statement__header">
          <div>
            <h2 className="c360-card__title">Account Statement</h2>
            <p className="c360-statement__subtitle">
              {customerName} &middot; {customerIdText} &middot; Period: {periodLabel}
            </p>
          </div>

          <form className="c360-statement__filters" onSubmit={handleApply}>
            <label className="c360-statement__date-field">
              <span>From Date</span>
              <input
                type="date"
                value={fromDate}
                onChange={(event) => setFromDate(event.target.value)}
                className="c360-date-input"
              />
            </label>
            <label className="c360-statement__date-field">
              <span>To Date</span>
              <input
                type="date"
                value={toDate}
                onChange={(event) => setToDate(event.target.value)}
                className="c360-date-input"
              />
            </label>
            <button type="submit" className="c360-btn c360-btn--primary c360-btn--sm">
              Apply Filter
            </button>
            {(fromDate || toDate || appliedPeriod.from || appliedPeriod.to) ? (
              <button
                type="button"
                className="c360-btn c360-btn--ghost c360-btn--sm"
                onClick={handleClear}
              >
                <RotateCcw size={14} />
                <span>Clear Filter</span>
              </button>
            ) : null}
          </form>
        </div>

        <div className="c360-statement__metrics">
          <div className="c360-mini-stat">
            <span>Opening Balance</span>
            <strong>Unavailable</strong>
          </div>
          <div className="c360-mini-stat">
            <span>Total Debit</span>
            <strong>Unavailable</strong>
          </div>
          <div className="c360-mini-stat">
            <span>Total Credit</span>
            <strong>Unavailable</strong>
          </div>
          <div className="c360-mini-stat">
            <span>Current Outstanding Balance</span>
            <strong className="c360-text-amber">{currentBalance}</strong>
          </div>
        </div>
      </section>

      <section className="c360-card c360-statement__unavailable" aria-label="Ledger statement unavailable">
        <div className="c360-statement__notice-icon" aria-hidden="true">
          <BookOpenCheck size={24} />
        </div>
        <h3>Authoritative Account Statement Endpoint Unavailable</h3>
        <p>
          The backend records chronological debit, credit, opening payment, void, and reversal entries in its
          internal <code>CustomerLedgers</code> store, but no customer ledger API endpoint is currently exposed to
          retrieve those running balances.
        </p>
        <div className="c360-statement__notice-meta">
          <AlertCircle size={15} aria-hidden="true" />
          <span>
            To preserve accounting accuracy and avoid reconstructing mismatched opening or running balances from
            non-cancelled list endpoints, statement rows are withheld until a ledger endpoint is available.
          </span>
        </div>
      </section>
    </div>
  )
}
