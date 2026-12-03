import { ArrowLeft, Pencil, RefreshCw, Trash2 } from 'lucide-react'
import { StatusBadge } from '../../../../components/erp'
import { formatPersonName } from '../../../../validators/nameValidator'
import { getCustomerInitials, getCustomerSinceText } from '../customerDetailsUtils'
import './CustomerProfileHeader.css'

export default function CustomerProfileHeader({
  customer,
  loading,
  canEdit,
  canDelete,
  onBack,
  onEdit,
  onDelete,
  onRefresh,
}) {
  const customerName = formatPersonName(customer?.name) || 'Unnamed Customer'
  const customerCode = customer?.customerCode || (customer?.id ? `CUST-${String(customer.id).padStart(4, '0')}` : '')
  const customerType = customer?.customerType || (customer?.company ? customer.company : '')
  const customerSince = getCustomerSinceText(customer?.createdAt)
  const avatarUrl = customer?.avatarUrl || customer?.profileImage || ''
  const initials = getCustomerInitials(customer)
  const rawStatus = String(customer?.status || '').trim()
  const lowerStatus = rawStatus.toLowerCase()
  const statusType = lowerStatus === 'active'
    ? 'active'
    : lowerStatus === 'blocked' || lowerStatus === 'inactive'
      ? 'failed'
      : 'pending'

  return (
    <div className="c360-header-wrap">
      <div className="c360-breadcrumb-bar">
        <button
          type="button"
          className="c360-back-btn"
          onClick={onBack}
          aria-label="Back to Customers List"
        >
          <ArrowLeft size={16} />
          <span>Back</span>
        </button>
        <nav className="c360-breadcrumb" aria-label="Breadcrumb">
          <button type="button" className="c360-breadcrumb__link" onClick={onBack}>
            Customers
          </button>
          <span className="c360-breadcrumb__sep" aria-hidden="true">/</span>
          <span className="c360-breadcrumb__current" aria-current="page">
            Customer Details
          </span>
        </nav>
      </div>

      {loading ? (
        <section className="c360-profile-card c360-profile-card--skeleton" aria-busy="true" aria-label="Loading customer profile">
          <div className="c360-profile-card__left">
            <div className="c360-skeleton c360-skeleton--avatar" />
            <div className="c360-profile-card__meta">
              <div className="c360-skeleton c360-skeleton--title" />
              <div className="c360-skeleton c360-skeleton--line" />
              <div className="c360-skeleton c360-skeleton--line-sm" />
            </div>
          </div>
          <div className="c360-profile-card__actions">
            <div className="c360-skeleton c360-skeleton--btn" />
          </div>
        </section>
      ) : customer ? (
        <section className="c360-profile-card" aria-label="Customer profile header">
          <div className="c360-profile-card__left">
            <div className="c360-avatar" aria-hidden="true">
              {avatarUrl ? (
                <img src={avatarUrl} alt={customerName} className="c360-avatar__img" />
              ) : (
                <span>{initials}</span>
              )}
            </div>

            <div className="c360-profile-card__identity">
              <div className="c360-profile-card__title-row">
                <h1 className="c360-profile-card__name">{customerName}</h1>
                {rawStatus ? (
                  <StatusBadge type={statusType} status={rawStatus}>
                    {rawStatus}
                  </StatusBadge>
                ) : null}
              </div>

              {(customerCode || customerType) ? (
                <p className="c360-profile-card__subline">
                  {customerCode ? <span className="c360-profile-card__code">{customerCode}</span> : null}
                  {customerCode && customerType ? <span className="c360-dot" aria-hidden="true">&middot;</span> : null}
                  {customerType ? <span>{customerType}</span> : null}
                </p>
              ) : null}

              {customerSince ? (
                <p className="c360-profile-card__since">
                  Customer since {customerSince}
                </p>
              ) : null}
            </div>
          </div>

          <div className="c360-profile-card__actions">
            <button
              type="button"
              className="c360-btn c360-btn--ghost"
              onClick={onRefresh}
              title="Refresh customer data"
            >
              <RefreshCw size={15} />
              <span>Refresh</span>
            </button>
            {canEdit ? (
              <button
                type="button"
                className="c360-btn c360-btn--primary"
                onClick={() => onEdit(customer)}
              >
                <Pencil size={15} />
                <span>Edit Profile</span>
              </button>
            ) : null}
            {canDelete ? (
              <button
                type="button"
                className="c360-btn c360-btn--danger"
                onClick={() => onDelete(customer)}
                aria-label="Delete customer"
              >
                <Trash2 size={15} />
                <span>Delete</span>
              </button>
            ) : null}
          </div>
        </section>
      ) : null}
    </div>
  )
}
