import { formatDate, formatDateTime, toDateInputValue } from '../../../utils/helpers'
import { formatPersonName } from '../../../validators/nameValidator'

export function getCustomerInitials(customer) {
  const source = String(customer?.name || customer?.company || 'Customer').trim()
  const parts = source.split(/\s+/).filter(Boolean)
  if (parts.length === 0) return 'CU'
  return parts.slice(0, 2).map((part) => part[0]).join('').toUpperCase()
}

export function getCustomerSinceText(value) {
  const iso = toDateInputValue(value)
  if (!iso) return ''
  const [year, month, day] = iso.split('-').map(Number)
  if (!year || !month || !day) return ''
  const date = new Date(year, month - 1, day)
  if (Number.isNaN(date.getTime())) return ''
  return date.toLocaleDateString('en-IN', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  })
}

export function formatAddressRecord(address) {
  if (!address || typeof address !== 'object') return ''
  const lines = [
    address.addressLine || address.AddressLine || address.addressLine1 || address.AddressLine1,
    address.addressLine2 || address.AddressLine2,
    [
      address.city || address.City,
      address.state || address.State,
      address.pincode || address.Pincode || address.postalCode || address.PostalCode,
    ]
      .map((part) => String(part || '').trim())
      .filter(Boolean)
      .join(', '),
    address.country || address.Country,
  ]
    .map((part) => String(part || '').trim())
    .filter(Boolean)

  return lines.join(', ')
}

export function getCustomerTypedAddress(customer, typeKeyword) {
  if (!customer) return ''
  const keyword = String(typeKeyword || '').toLowerCase()
  const addresses = Array.isArray(customer.addresses) ? customer.addresses : []
  const match = addresses.find((item) =>
    String(item?.addressType || item?.AddressType || item?.type || '')
      .toLowerCase()
      .includes(keyword),
  )

  if (match) {
    const formatted = formatAddressRecord(match)
    if (formatted) return formatted
  }

  if (keyword === 'billing') {
    const primary = addresses.find((item) => item?.isPrimary) || addresses[0]
    return formatAddressRecord(primary) || String(customer.address || customer.city || '').trim()
  }

  return ''
}

export function getAlternatePhone(customer) {
  if (!customer) return ''
  const directAlt = String(
    customer.alternatePhone || customer.AlternatePhone || customer.alternateMobile || customer.AlternateMobile || '',
  ).trim()
  if (directAlt) return directAlt

  const primaryPhone = String(customer.phone || '').trim()
  const contacts = Array.isArray(customer.contacts) ? customer.contacts : []
  const secondaryContact = contacts.find((contact) => {
    const contactPhone = String(contact?.phone || contact?.Phone || '').trim()
    return contactPhone && contactPhone !== primaryPhone
  })

  return secondaryContact ? String(secondaryContact.phone || secondaryContact.Phone || '').trim() : ''
}

export function getInvoiceStatusKey(invoice) {
  const status = String(invoice?.status || '').trim().toLowerCase()
  const balance = Number(invoice?.balanceAmount ?? 0)
  const dueDate = invoice?.dueDate

  if (status.includes('cancel')) return 'cancelled'
  if (status.includes('draft')) return 'draft'

  const isOverdue = balance > 0
    && dueDate
    && new Date(`${String(dueDate).slice(0, 10)}T23:59:59`) < new Date()

  if (isOverdue || status.includes('overdue')) return 'overdue'
  if (status.includes('unpaid') && Number(invoice?.paidAmount || 0) <= 0) return 'unpaid'
  if (status.includes('partial')) return 'partial'
  if (status.includes('paid') || balance <= 0) return 'paid'
  return 'unpaid'
}

export function getInvoiceStatusMeta(invoice) {
  const key = getInvoiceStatusKey(invoice)
  if (key === 'paid') return { key, label: 'Paid', badgeType: 'success' }
  if (key === 'partial') return { key, label: 'Partial', badgeType: 'partial' }
  if (key === 'overdue') return { key, label: 'Overdue', badgeType: 'failed' }
  if (key === 'cancelled') return { key, label: 'Cancelled', badgeType: 'cancelled' }
  if (key === 'draft') return { key, label: 'Draft', badgeType: 'draft' }
  return { key: 'unpaid', label: 'Unpaid', badgeType: 'failed' }
}

export function normalizePaymentStatusKey(payment) {
  const raw = String(payment?.status || '').trim().toLowerCase()
  if (payment?.isCancelled || raw === 'cancelled' || raw === 'canceled') return 'cancelled'
  if (raw === 'reversed' || raw === 'voided') return 'reversed'
  if (raw === 'failed') return 'failed'
  if (
    raw === 'completed'
    || raw === 'success'
    || raw === 'paid'
    || raw === 'reconciled'
    || raw === 'posted'
    || raw === 'received'
  ) {
    return 'success'
  }
  return 'pending'
}

export function getPaymentStatusMeta(payment) {
  const key = normalizePaymentStatusKey(payment)
  if (key === 'success') return { key, label: 'Success', badgeType: 'success' }
  if (key === 'cancelled') return { key, label: 'Cancelled', badgeType: 'cancelled' }
  if (key === 'reversed') return { key, label: 'Reversed', badgeType: 'draft' }
  if (key === 'failed') return { key, label: 'Failed', badgeType: 'failed' }
  return { key: 'pending', label: 'Pending', badgeType: 'pending' }
}

export function isEffectivePayment(payment) {
  const key = normalizePaymentStatusKey(payment)
  return key !== 'cancelled' && key !== 'failed' && key !== 'reversed'
}

export function getDateTimestamp(value) {
  if (!value) return 0
  const date = new Date(value)
  return Number.isNaN(date.getTime()) ? 0 : date.getTime()
}

export function filterCustomerInvoices(allInvoices = [], customerId) {
  if (!customerId) return []
  const targetId = String(customerId).trim()
  return allInvoices
    .filter((invoice) => {
      if (!invoice) return false
      if (invoice.isCancelled || String(invoice.status || '').toLowerCase() === 'cancelled') {
        return false
      }
      if (String(invoice.invoiceType || 'SALES').toUpperCase() === 'PROFORMA') {
        return false
      }
      return String(invoice.customerId ?? invoice.CustomerId ?? '').trim() === targetId
    })
    .sort((a, b) => {
      const dateDiff = getDateTimestamp(b.invoiceDate || b.createdAt) - getDateTimestamp(a.invoiceDate || a.createdAt)
      if (dateDiff !== 0) return dateDiff
      return Number(b.invoiceId || b.id || 0) - Number(a.invoiceId || a.id || 0)
    })
}

export function filterCustomerPayments(allPayments = [], customerInvoices = [], customerId) {
  if (!customerId) return []
  const targetId = String(customerId).trim()
  const invoiceIds = new Set(
    customerInvoices
      .map((inv) => String(inv.invoiceId ?? inv.id ?? '').trim())
      .filter(Boolean),
  )

  return allPayments
    .filter((payment) => {
      if (!payment) return false
      const paymentCustomerId = String(payment.customerId ?? payment.CustomerId ?? '').trim()
      if (paymentCustomerId) {
        return paymentCustomerId === targetId
      }
      const paymentInvoiceId = String(payment.invoiceId ?? payment.InvoiceId ?? '').trim()
      return Boolean(paymentInvoiceId && invoiceIds.has(paymentInvoiceId))
    })
    .sort((a, b) => {
      const dateDiff = getDateTimestamp(b.paymentDate || b.createdAt) - getDateTimestamp(a.paymentDate || a.createdAt)
      if (dateDiff !== 0) return dateDiff
      return Number(b.paymentId || b.id || 0) - Number(a.paymentId || a.id || 0)
    })
}

export function computeCustomerFinancials({
  customer,
  customerInvoices = [],
  customerPayments = [],
  invoicesError = false,
  paymentsError = false,
}) {
  const hasCustomer = Boolean(customer)
  const authoritativeOutstanding = hasCustomer
    ? Math.max(0, Number(customer.outstandingBalance ?? 0))
    : null

  if (invoicesError) {
    return {
      hasFinancials: false,
      totalInvoiced: null,
      totalReceived: null,
      outstandingBalance: authoritativeOutstanding,
      totalInvoices: null,
      totalReturned: null,
      effectivePaymentsTotal: null,
    }
  }

  const totalInvoices = customerInvoices.length
  const totalInvoiced = customerInvoices.reduce((sum, inv) => sum + Number(inv.totalAmount || 0), 0)
  const totalPaidFromInvoices = customerInvoices.reduce((sum, inv) => sum + Number(inv.paidAmount || 0), 0)
  const totalReturned = customerInvoices.reduce((sum, inv) => sum + Number(inv.returnedAmount || 0), 0)

  const effectivePaymentsTotal = !paymentsError
    ? customerPayments
        .filter(isEffectivePayment)
        .reduce((sum, payment) => sum + Number(payment.amount || 0), 0)
    : null

  // invoice.paidAmount reflects both opening invoice payments and CustomerPayments records without double-counting
  const totalReceived = totalPaidFromInvoices
  const invoiceBalanceSum = customerInvoices.reduce(
    (sum, inv) => sum + Number(inv.adjustedOutstanding ?? inv.balanceAmount ?? 0),
    0,
  )
  const outstandingBalance = authoritativeOutstanding !== null ? authoritativeOutstanding : invoiceBalanceSum

  return {
    hasFinancials: true,
    totalInvoiced,
    totalReceived,
    outstandingBalance,
    totalInvoices,
    totalReturned,
    effectivePaymentsTotal,
  }
}

export function buildCustomerTimeline({
  customer,
  history = [],
  customerInvoices = [],
  customerPayments = [],
  auditLogs = [],
}) {
  const events = []
  const seenKeys = new Set()

  const addEvent = (event) => {
    const dedupKey = event.dedupKey
    if (dedupKey && seenKeys.has(dedupKey)) return
    if (dedupKey) seenKeys.add(dedupKey)
    events.push(event)
  }

  customerPayments.forEach((payment) => {
    const paymentNum = payment.paymentNumber || `PAY-${payment.paymentId || payment.id}`
    const statusMeta = getPaymentStatusMeta(payment)
    const isCancelled = statusMeta.key === 'cancelled' || statusMeta.key === 'reversed' || statusMeta.key === 'failed'
    addEvent({
      id: `payment-${payment.paymentId || payment.id || paymentNum}`,
      dedupKey: `payment-${paymentNum}`.toLowerCase(),
      category: isCancelled ? 'neutral' : 'payment',
      title: isCancelled ? `Payment ${statusMeta.label}` : 'Payment Received',
      amount: Number(payment.amount || 0),
      reference: paymentNum,
      secondaryReference: payment.invoiceNumber || '',
      description: payment.paymentMethod ? `Via ${payment.paymentMethod}` : '',
      timestamp: payment.cancelledAt || payment.paymentDate || payment.createdAt,
      recordedBy: payment.createdBy || '',
      dateLabel: formatDate(payment.cancelledAt || payment.paymentDate || payment.createdAt),
    })
  })

  customerInvoices.forEach((invoice) => {
    const invNum = invoice.invoiceNumber || `INV-${invoice.invoiceId || invoice.id}`
    addEvent({
      id: `invoice-${invoice.invoiceId || invoice.id || invNum}`,
      dedupKey: `invoice-${invNum}`.toLowerCase(),
      category: 'invoice',
      title: 'Invoice Created',
      amount: Number(invoice.totalAmount || 0),
      reference: invNum,
      secondaryReference: invoice.status || '',
      description: invoice.paymentMethod && invoice.paymentMethod !== 'N/A' ? `Payment mode: ${invoice.paymentMethod}` : '',
      timestamp: invoice.invoiceDate || invoice.createdAt,
      recordedBy: '',
      dateLabel: formatDate(invoice.invoiceDate || invoice.createdAt),
    })
  })

  history.forEach((entry, index) => {
    const desc = String(entry.description || '').trim()
    const rawType = String(entry.activityType || entry.type || 'Activity').trim()
    const matchedPaymentRef = desc.match(/PAY-[\w-]+/i)?.[0]
    const matchedInvoiceRef = desc.match(/INV-[\w-]+/i)?.[0]

    if (matchedPaymentRef && seenKeys.has(`payment-${matchedPaymentRef}`.toLowerCase())) {
      return
    }
    if (matchedInvoiceRef && /invoice.*created|opening payment/i.test(desc) && seenKeys.has(`invoice-${matchedInvoiceRef}`.toLowerCase())) {
      return
    }

    const isPayment = /payment/i.test(rawType)
    const isInvoice = /invoice|sale|order/i.test(rawType)

    addEvent({
      id: `history-${entry.id || entry.activityId || index}`,
      category: isPayment ? 'payment' : isInvoice ? 'invoice' : 'customer',
      title: rawType === 'NOTE' || /note/i.test(rawType) ? 'Note Added' : rawType,
      amount: Number(entry.amount || 0) > 0 ? Number(entry.amount) : null,
      reference: matchedInvoiceRef || matchedPaymentRef || '',
      description: desc,
      timestamp: entry.createdAt || entry.date,
      recordedBy: entry.createdBy || '',
      dateLabel: formatDateTime(entry.createdAt || entry.date),
    })
  })

  auditLogs.forEach((log) => {
    const action = String(log.action || '').trim()
    const description = String(log.description || '').trim()
    const createdAt = log.createdAt
    if (!createdAt) return

    const matchedInv = description.match(/INV-[\w-]+/i)?.[0]
    const matchedPay = description.match(/PAY-[\w-]+/i)?.[0]
    if (matchedInv && /create/i.test(action) && seenKeys.has(`invoice-${matchedInv}`.toLowerCase())) return
    if (matchedPay && /payment/i.test(action) && seenKeys.has(`payment-${matchedPay}`.toLowerCase())) return

    const lowerAction = action.toLowerCase()
    const category = lowerAction.includes('payment')
      ? 'payment'
      : lowerAction.includes('invoice')
        ? 'invoice'
        : 'customer'

    addEvent({
      id: `audit-${log.id || log.logId || `${action}-${createdAt}`}`,
      category,
      title: action.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase()),
      amount: null,
      reference: matchedInv || matchedPay || '',
      description,
      timestamp: createdAt,
      recordedBy: log.userName || (log.userId ? `User #${log.userId}` : ''),
      dateLabel: formatDateTime(createdAt),
    })
  })

  if (customer?.createdAt) {
    const alreadyHasCreated = events.some((ev) => /customer\s*created/i.test(ev.title))
    if (!alreadyHasCreated) {
      addEvent({
        id: `customer-created-${customer.id}`,
        category: 'customer',
        title: 'Customer Created',
        amount: null,
        reference: customer.customerCode || '',
        description: `${formatPersonName(customer.name) || 'Customer'} registered in directory`,
        timestamp: customer.createdAt,
        recordedBy: '',
        dateLabel: formatDateTime(customer.createdAt),
      })
    }
  }

  return events.sort((a, b) => getDateTimestamp(b.timestamp) - getDateTimestamp(a.timestamp))
}
