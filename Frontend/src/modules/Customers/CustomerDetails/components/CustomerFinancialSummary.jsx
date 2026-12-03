import { Clock3, FileText, ReceiptText, Wallet } from 'lucide-react'
import { formatCurrency } from '../../../../utils/helpers'
import './CustomerFinancialSummary.css'

export default function CustomerFinancialSummary({ financials, loading }) {
  const cards = [
    {
      key: 'totalInvoiced',
      label: 'Total Invoiced',
      value: financials?.totalInvoiced !== null && financials?.totalInvoiced !== undefined
        ? formatCurrency(financials.totalInvoiced)
        : '—',
      tone: 'blue',
      icon: FileText,
    },
    {
      key: 'totalReceived',
      label: 'Total Received',
      value: financials?.totalReceived !== null && financials?.totalReceived !== undefined
        ? formatCurrency(financials.totalReceived)
        : '—',
      tone: 'emerald',
      icon: Wallet,
    },
    {
      key: 'outstandingBalance',
      label: 'Outstanding Balance',
      value: financials?.outstandingBalance !== null && financials?.outstandingBalance !== undefined
        ? formatCurrency(financials.outstandingBalance)
        : '—',
      tone: 'amber',
      icon: Clock3,
    },
    {
      key: 'totalInvoices',
      label: 'Total Invoices',
      value: financials?.totalInvoices !== null && financials?.totalInvoices !== undefined
        ? String(financials.totalInvoices).padStart(2, '0')
        : '—',
      tone: 'purple',
      icon: ReceiptText,
    },
  ]

  return (
    <section className="c360-kpi-grid" aria-label="Customer financial summary">
      {cards.map((card) => {
        const Icon = card.icon
        return (
          <article key={card.key} className="c360-kpi-card">
            <div className="c360-kpi-card__top">
              <span className="c360-kpi-card__label">{card.label}</span>
              <span className={`c360-kpi-card__icon c360-kpi-card__icon--${card.tone}`} aria-hidden="true">
                <Icon size={18} />
              </span>
            </div>
            {loading ? (
              <div className="c360-skeleton c360-skeleton--kpi" />
            ) : (
              <strong className={`c360-kpi-card__value c360-kpi-card__value--${card.tone}`}>
                {card.value}
              </strong>
            )}
          </article>
        )
      })}
    </section>
  )
}
