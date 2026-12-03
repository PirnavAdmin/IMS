import { PieChart } from 'lucide-react'
import { formatCurrency } from '../../../../utils/helpers'
import './CustomerPaymentOverview.css'

export default function CustomerPaymentOverview({ financials, loading, error }) {
  const totalInvoiced = Number(financials?.totalInvoiced ?? 0)
  const totalReceived = Number(financials?.totalReceived ?? 0)
  const outstandingBalance = Number(financials?.outstandingBalance ?? 0)
  const totalReturned = Number(financials?.totalReturned ?? 0)

  const hasValidTotals = Boolean(financials?.hasFinancials) && totalInvoiced > 0
  const rawCollectedPct = hasValidTotals
    ? Math.min(100, Math.max(0, (totalReceived / totalInvoiced) * 100))
    : 0
  const formattedPct = Number.isInteger(Number(rawCollectedPct.toFixed(2)))
    ? `${Math.round(rawCollectedPct)}%`
    : `${rawCollectedPct.toFixed(2)}%`

  const twoPartMatchesTotal = hasValidTotals
    && totalReceived >= 0
    && outstandingBalance >= 0
    && Math.abs((totalReceived + outstandingBalance) - totalInvoiced) <= 1

  const size = 152
  const strokeWidth = 18
  const radius = (size - strokeWidth) / 2
  const circumference = 2 * Math.PI * radius
  const chartBaseTotal = twoPartMatchesTotal
    ? totalInvoiced
    : Math.max(0, totalReceived) + Math.max(0, outstandingBalance)
  const receivedRatio = chartBaseTotal > 0 ? Math.min(1, Math.max(0, totalReceived / chartBaseTotal)) : 0
  const receivedDash = receivedRatio * circumference
  const outstandingDash = Math.max(0, circumference - receivedDash)

  return (
    <section className="c360-card c360-payment-overview" aria-label="Payment overview">
      <div className="c360-card__header">
        <h2 className="c360-card__title">Payment Overview</h2>
      </div>

      {loading ? (
        <div className="c360-payment-overview__skeleton">
          <div className="c360-skeleton c360-skeleton--donut" />
          <div className="c360-payment-overview__legend-skel">
            <div className="c360-skeleton c360-skeleton--line" />
            <div className="c360-skeleton c360-skeleton--line-sm" />
          </div>
        </div>
      ) : error ? (
        <div className="c360-payment-overview__empty">
          <PieChart size={26} />
          <p>Unable to load invoice and payment totals right now.</p>
        </div>
      ) : !hasValidTotals ? (
        <div className="c360-payment-overview__empty">
          <PieChart size={26} />
          <p>No applicable invoice transactions yet.</p>
          {outstandingBalance > 0 ? (
            <span className="c360-payment-overview__note">
              Current Outstanding Balance: {formatCurrency(outstandingBalance)}
            </span>
          ) : null}
        </div>
      ) : (
        <div className="c360-payment-overview__body">
          <div className="c360-payment-overview__chart-row">
            <div className="c360-donut-wrap">
              <svg
                className="c360-donut"
                width={size}
                height={size}
                viewBox={`0 0 ${size} ${size}`}
                role="img"
                aria-label={`${formattedPct} collected out of ${formatCurrency(totalInvoiced)}`}
              >
                <circle
                  cx={size / 2}
                  cy={size / 2}
                  r={radius}
                  fill="none"
                  stroke="#f1f5f9"
                  strokeWidth={strokeWidth}
                />
                {outstandingDash > 0 ? (
                  <circle
                    cx={size / 2}
                    cy={size / 2}
                    r={radius}
                    fill="none"
                    stroke="#d97706"
                    strokeWidth={strokeWidth}
                    strokeDasharray={`${circumference} ${circumference}`}
                    strokeDashoffset={0}
                    transform={`rotate(-90 ${size / 2} ${size / 2})`}
                  />
                ) : null}
                {receivedDash > 0 ? (
                  <circle
                    cx={size / 2}
                    cy={size / 2}
                    r={radius}
                    fill="none"
                    stroke="#059669"
                    strokeWidth={strokeWidth}
                    strokeDasharray={`${receivedDash} ${circumference}`}
                    strokeDashoffset={0}
                    strokeLinecap={receivedDash > 4 && outstandingDash > 4 ? 'butt' : 'round'}
                    transform={`rotate(-90 ${size / 2} ${size / 2})`}
                  />
                ) : null}
              </svg>
              <div className="c360-donut__center">
                <strong>{formattedPct}</strong>
                <span>Collected</span>
              </div>
            </div>

            <div className="c360-payment-overview__legend">
              <div className="c360-legend-item">
                <div className="c360-legend-item__label">
                  <span className="c360-legend-dot c360-legend-dot--emerald" aria-hidden="true" />
                  <span>Received</span>
                </div>
                <strong className="c360-legend-item__amount c360-legend-item__amount--emerald">
                  {formatCurrency(totalReceived)}
                </strong>
              </div>

              <div className="c360-legend-item">
                <div className="c360-legend-item__label">
                  <span className="c360-legend-dot c360-legend-dot--amber" aria-hidden="true" />
                  <span>Outstanding</span>
                </div>
                <strong className="c360-legend-item__amount c360-legend-item__amount--amber">
                  {formatCurrency(outstandingBalance)}
                </strong>
              </div>
            </div>
          </div>

          <div className="c360-payment-overview__footer">
            <span>Total Invoiced:</span>
            <strong>{formatCurrency(totalInvoiced)}</strong>
            {!twoPartMatchesTotal && totalReturned > 0 ? (
              <span className="c360-payment-overview__note">
                Includes {formatCurrency(totalReturned)} in sales returns/credits
              </span>
            ) : !twoPartMatchesTotal ? (
              <span className="c360-payment-overview__note">
                Reflects authoritative customer balance adjustments
              </span>
            ) : null}
          </div>
        </div>
      )}
    </section>
  )
}
