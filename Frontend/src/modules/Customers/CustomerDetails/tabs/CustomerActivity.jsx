import { CheckCircle2, Clock3, FileText, UserCheck } from 'lucide-react'
import { useMemo } from 'react'
import { formatCurrency } from '../../../../utils/helpers'
import { buildCustomerTimeline } from '../customerDetailsUtils'
import './CustomerActivity.css'

export default function CustomerActivity({
  customer,
  history = [],
  invoices = [],
  payments = [],
  auditLogs = [],
  loading,
  error,
  onRetry,
}) {
  const timeline = useMemo(
    () =>
      buildCustomerTimeline({
        customer,
        history,
        customerInvoices: invoices,
        customerPayments: payments,
        auditLogs,
      }),
    [auditLogs, customer, history, invoices, payments],
  )

  return (
    <section className="c360-card c360-activity" aria-label="Customer activity timeline">
      <div className="c360-card__header">
        <h2 className="c360-card__title">Customer Activity</h2>
      </div>

      {loading ? (
        <div className="c360-table-skeleton">
          {Array.from({ length: 4 }).map((_, idx) => (
            <div key={idx} className="c360-skeleton c360-skeleton--row" />
          ))}
        </div>
      ) : error && timeline.length === 0 ? (
        <div className="c360-inline-state c360-inline-state--error">
          <span>{error}</span>
          <button type="button" className="c360-btn c360-btn--ghost" onClick={onRetry}>
            Retry
          </button>
        </div>
      ) : timeline.length === 0 ? (
        <div className="c360-inline-state">
          <Clock3 size={20} />
          <span>No customer activity available.</span>
        </div>
      ) : (
        <ol className="c360-timeline">
          {timeline.map((event) => {
            const Icon = event.category === 'payment'
              ? CheckCircle2
              : event.category === 'invoice'
                ? FileText
                : UserCheck

            return (
              <li key={event.id} className="c360-timeline__item">
                <span className={`c360-timeline__marker c360-timeline__marker--${event.category}`} aria-hidden="true">
                  <Icon size={15} />
                </span>

                <div className="c360-timeline__content">
                  <div className="c360-timeline__top">
                    <strong className="c360-timeline__title">{event.title}</strong>
                    {event.amount !== null && event.amount !== undefined ? (
                      <strong className={`c360-timeline__amount c360-mono ${event.category === 'payment' ? 'c360-text-emerald' : ''}`.trim()}>
                        {formatCurrency(event.amount)}
                      </strong>
                    ) : null}
                  </div>

                  {(event.reference || event.secondaryReference) ? (
                    <div className="c360-timeline__refs">
                      {event.reference ? <span className="c360-mono">{event.reference}</span> : null}
                      {event.reference && event.secondaryReference ? <span aria-hidden="true">&middot;</span> : null}
                      {event.secondaryReference ? <span>{event.secondaryReference}</span> : null}
                    </div>
                  ) : null}

                  {event.description ? (
                    <p className="c360-timeline__desc">{event.description}</p>
                  ) : null}

                  <div className="c360-timeline__meta">
                    <time>{event.dateLabel}</time>
                    {event.recordedBy ? (
                      <>
                        <span aria-hidden="true">&middot;</span>
                        <span>Recorded by {event.recordedBy}</span>
                      </>
                    ) : null}
                  </div>
                </div>
              </li>
            )
          })}
        </ol>
      )}
    </section>
  )
}
