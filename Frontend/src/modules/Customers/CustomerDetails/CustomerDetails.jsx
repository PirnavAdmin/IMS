import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { AlertTriangle, Download, LoaderCircle, Printer } from 'lucide-react'
import { apiRequest, getResponseList } from '../../../api/apiClient'
import {
  getBusinessDetails,
  getCustomerPayments,
  getInvoiceById,
  getInvoiceCompanyProfile,
  getInvoices,
} from '../../../api/businessApi'
import {
  CUSTOMER_DATA_UPDATED_EVENT,
  getCustomerById,
  getCustomerHistory,
} from '../../../api/customersApi'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { showToast } from '../../../components/common/toast'
import FormModal from '../../../layouts/FormModal'
import { CustomerPaymentReceiptDialog } from '../../Payments/PaymentModule'
import InvoiceDocument from '../../POS/Sales/InvoiceDocument'
import {
  buildInvoiceDocumentModel,
  validateInvoiceDocumentModel,
} from '../../POS/Sales/invoiceDocumentModel'
import CustomerFinancialSummary from './components/CustomerFinancialSummary'
import CustomerProfileHeader from './components/CustomerProfileHeader'
import {
  computeCustomerFinancials,
  filterCustomerInvoices,
  filterCustomerPayments,
} from './customerDetailsUtils'
import CustomerActivity from './tabs/CustomerActivity'
import CustomerInvoices from './tabs/CustomerInvoices'
import CustomerOverview from './tabs/CustomerOverview'
import CustomerPayments from './tabs/CustomerPayments'
import CustomerStatement from './tabs/CustomerStatement'
import './CustomerDetails.css'

const TABS = [
  { key: 'overview', label: 'Overview' },
  { key: 'invoices', label: 'Invoices' },
  { key: 'payments', label: 'Payments' },
  { key: 'statement', label: 'Account Statement' },
  { key: 'activity', label: 'Activity' },
]

async function fetchAllInvoicesForCustomer() {
  const firstResponse = await getInvoices({ page: 1, pageSize: 500 })
  if (!firstResponse?.success) {
    return firstResponse
  }

  const allRows = [...(firstResponse.data ?? [])]
  const totalPages = Number(firstResponse.meta?.totalPages || 1)

  if (totalPages > 1) {
    const pageRequests = []
    for (let page = 2; page <= totalPages; page += 1) {
      pageRequests.push(getInvoices({ page, pageSize: 500 }))
    }

    const pageResponses = await Promise.all(pageRequests)
    for (const pageResponse of pageResponses) {
      if (!pageResponse?.success) {
        return {
          success: false,
          error: pageResponse?.error || 'Unable to load complete invoice history.',
        }
      }
      allRows.push(...(pageResponse.data ?? []))
    }
  }

  return {
    success: true,
    data: allRows,
  }
}

export default function CustomerDetails({
  customerId,
  canEdit,
  canDelete,
  onBack,
  onEdit,
  onDelete,
  refreshSignal = 0,
}) {
  const [activeTab, setActiveTab] = useState('overview')
  const [customer, setCustomer] = useState(null)
  const [customerLoading, setCustomerLoading] = useState(true)
  const [customerError, setCustomerError] = useState('')

  const [allInvoices, setAllInvoices] = useState([])
  const [invoicesLoading, setInvoicesLoading] = useState(true)
  const [invoicesError, setInvoicesError] = useState('')

  const [allPayments, setAllPayments] = useState([])
  const [paymentsLoading, setPaymentsLoading] = useState(true)
  const [paymentsError, setPaymentsError] = useState('')

  const [history, setHistory] = useState([])
  const [historyLoading, setHistoryLoading] = useState(true)
  const [historyError, setHistoryError] = useState('')

  const [auditLogs, setAuditLogs] = useState([])
  const [businessProfile, setBusinessProfile] = useState({})

  const [invoiceModal, setInvoiceModal] = useState({
    open: false,
    loading: false,
    invoice: null,
    model: null,
    error: '',
    action: '',
  })
  const [receiptTarget, setReceiptTarget] = useState(null)

  const activeRequestIdRef = useRef(0)

  const loadCustomer360Data = useCallback(async ({ silent = false } = {}) => {
    if (!customerId) return
    const requestId = activeRequestIdRef.current + 1
    activeRequestIdRef.current = requestId

    if (!silent) {
      setCustomerLoading(true)
      setInvoicesLoading(true)
      setPaymentsLoading(true)
      setHistoryLoading(true)
    }
    setCustomerError('')
    setInvoicesError('')
    setPaymentsError('')
    setHistoryError('')

    const customerPromise = getCustomerById(customerId).catch((err) => ({
      success: false,
      error: err instanceof Error ? err.message : 'Unable to load customer details.',
    }))
    const invoicesPromise = fetchAllInvoicesForCustomer().catch((err) => ({
      success: false,
      error: err instanceof Error ? err.message : 'Unable to load customer invoices.',
    }))
    const paymentsPromise = getCustomerPayments().catch((err) => ({
      success: false,
      error: err instanceof Error ? err.message : 'Unable to load customer payments.',
    }))
    const historyPromise = getCustomerHistory(customerId).catch((err) => ({
      success: false,
      error: err instanceof Error ? err.message : 'Unable to load customer activity.',
    }))
    const companyPromise = getInvoiceCompanyProfile().catch(() => ({ success: false }))
    const businessPromise = getBusinessDetails().catch(() => ({ success: false }))
    const auditPromise = apiRequest(API_ENDPOINTS.auditLogs.list, {
      query: { page: 1, pageSize: 100 },
    }).catch(() => ({ success: false }))

    const [
      customerRes,
      invoicesRes,
      paymentsRes,
      historyRes,
      companyRes,
      businessRes,
      auditRes,
    ] = await Promise.all([
      customerPromise,
      invoicesPromise,
      paymentsPromise,
      historyPromise,
      companyPromise,
      businessPromise,
      auditPromise,
    ])

    if (activeRequestIdRef.current !== requestId) {
      return
    }

    if (customerRes?.success && customerRes?.data) {
      setCustomer(customerRes.data)
      setCustomerError('')
    } else {
      setCustomer(null)
      setCustomerError(customerRes?.error || 'Customer record could not be loaded.')
    }
    setCustomerLoading(false)

    if (invoicesRes?.success && Array.isArray(invoicesRes?.data)) {
      setAllInvoices(invoicesRes.data)
      setInvoicesError('')
    } else {
      setAllInvoices([])
      setInvoicesError(invoicesRes?.error || 'Unable to load customer invoices right now.')
    }
    setInvoicesLoading(false)

    if (paymentsRes?.success && Array.isArray(paymentsRes?.data)) {
      setAllPayments(paymentsRes.data)
      setPaymentsError('')
    } else {
      setAllPayments([])
      setPaymentsError(paymentsRes?.error || 'Unable to load customer payments right now.')
    }
    setPaymentsLoading(false)

    if (historyRes?.success && Array.isArray(historyRes?.data)) {
      setHistory(historyRes.data)
      setHistoryError('')
    } else {
      setHistory([])
      setHistoryError(historyRes?.error || 'Unable to load customer activity history.')
    }
    setHistoryLoading(false)

    const mergedProfile = {
      ...(businessRes?.success && businessRes?.data ? businessRes.data : {}),
      ...(companyRes?.success && companyRes?.data ? companyRes.data : {}),
    }
    if (Object.keys(mergedProfile).length > 0) {
      setBusinessProfile(mergedProfile)
    }

    if (auditRes?.success) {
      setAuditLogs(getResponseList(auditRes))
    } else {
      setAuditLogs([])
    }
  }, [customerId])

  useEffect(() => {
    setActiveTab('overview')
    setCustomer(null)
    setAllInvoices([])
    setAllPayments([])
    setHistory([])
    setAuditLogs([])
    setReceiptTarget(null)
    setInvoiceModal({ open: false, loading: false, invoice: null, model: null, error: '', action: '' })
    loadCustomer360Data()
  }, [customerId, loadCustomer360Data])

  useEffect(() => {
    if (refreshSignal > 0) {
      loadCustomer360Data({ silent: true })
    }
  }, [refreshSignal, loadCustomer360Data])

  useEffect(() => {
    function handleLiveUpdate() {
      loadCustomer360Data({ silent: true })
    }

    window.addEventListener('invoice-workflow-updated', handleLiveUpdate)
    window.addEventListener('ims:invoice-workflow-updated', handleLiveUpdate)
    window.addEventListener(CUSTOMER_DATA_UPDATED_EVENT, handleLiveUpdate)
    return () => {
      window.removeEventListener('invoice-workflow-updated', handleLiveUpdate)
      window.removeEventListener('ims:invoice-workflow-updated', handleLiveUpdate)
      window.removeEventListener(CUSTOMER_DATA_UPDATED_EVENT, handleLiveUpdate)
    }
  }, [loadCustomer360Data])

  const customerInvoices = useMemo(
    () => filterCustomerInvoices(allInvoices, customerId),
    [allInvoices, customerId],
  )

  const customerPayments = useMemo(() => {
    if (invoicesError) return []
    return filterCustomerPayments(allPayments, customerInvoices, customerId)
  }, [allPayments, customerId, customerInvoices, invoicesError])

  const invoiceById = useMemo(
    () => new Map(customerInvoices.map((inv) => [String(inv.invoiceId ?? inv.id ?? ''), inv])),
    [customerInvoices],
  )

  const customerAuditLogs = useMemo(() => {
    if (!auditLogs.length || !customerId) return []
    const targetId = String(customerId).trim()
    const invNumbers = new Set(customerInvoices.map((inv) => String(inv.invoiceNumber || '').toLowerCase()).filter(Boolean))
    const payNumbers = new Set(customerPayments.map((pay) => String(pay.paymentNumber || '').toLowerCase()).filter(Boolean))

    return auditLogs.filter((log) => {
      const table = String(log.tableName || '').toLowerCase()
      const recordId = String(log.recordId ?? '')
      const desc = String(log.description || '').toLowerCase()

      if (table === 'customers' && recordId === targetId) return true
      if (table === 'invoices' && invoiceById.has(recordId)) return true
      for (const invNum of invNumbers) {
        if (desc.includes(invNum)) return true
      }
      for (const payNum of payNumbers) {
        if (desc.includes(payNum)) return true
      }
      return false
    })
  }, [auditLogs, customerId, customerInvoices, customerPayments, invoiceById])

  const financials = useMemo(
    () =>
      computeCustomerFinancials({
        customer,
        customerInvoices,
        customerPayments,
        invoicesError: Boolean(invoicesError),
        paymentsError: Boolean(paymentsError),
      }),
    [customer, customerInvoices, customerPayments, invoicesError, paymentsError],
  )

  const handleOpenInvoiceView = useCallback(async (invoiceOrRef) => {
    const id = invoiceOrRef?.invoiceId ?? invoiceOrRef?.id
    if (!id) {
      showToast({
        type: 'warning',
        title: 'Invoice Preview',
        message: 'Invoice identifier is unavailable.',
      })
      return
    }

    setInvoiceModal({
      open: true,
      loading: true,
      invoice: invoiceOrRef,
      model: null,
      error: '',
      action: '',
    })

    try {
      const [invoiceResponse, companyResponse] = await Promise.all([
        getInvoiceById(id),
        Object.keys(businessProfile).length > 0
          ? Promise.resolve({ success: true, data: businessProfile })
          : getInvoiceCompanyProfile(),
      ])

      if (!invoiceResponse?.success || !invoiceResponse?.data) {
        throw new Error(invoiceResponse?.error || 'Unable to load complete invoice data.')
      }

      const fullInvoice = {
        ...invoiceOrRef,
        ...invoiceResponse.data,
        items: invoiceResponse.data.items?.length
          ? invoiceResponse.data.items
          : invoiceOrRef?.items || [],
      }

      const model = buildInvoiceDocumentModel(fullInvoice, {
        customer,
        companyProfile: companyResponse?.success ? companyResponse.data : businessProfile,
      })
      const validationError = validateInvoiceDocumentModel(model)
      if (validationError) {
        throw new Error(validationError)
      }

      setInvoiceModal({
        open: true,
        loading: false,
        invoice: fullInvoice,
        model,
        error: '',
        action: '',
      })
    } catch (err) {
      setInvoiceModal({
        open: true,
        loading: false,
        invoice: null,
        model: null,
        error: err instanceof Error ? err.message : 'Unable to load invoice details.',
        action: '',
      })
    }
  }, [businessProfile, customer])

  async function handlePrintInvoice() {
    if (!invoiceModal.model) return
    setInvoiceModal((prev) => ({ ...prev, action: 'print' }))
    try {
      const { printInvoiceDocument } = await import('../../POS/Sales/invoicePdf')
      await printInvoiceDocument(invoiceModal.model)
    } catch (err) {
      showToast({
        type: 'error',
        title: 'Invoices',
        message: err instanceof Error ? err.message : 'Unable to print invoice.',
      })
    } finally {
      setInvoiceModal((prev) => ({ ...prev, action: '' }))
    }
  }

  async function handleDownloadInvoicePdf() {
    if (!invoiceModal.model) return
    setInvoiceModal((prev) => ({ ...prev, action: 'pdf' }))
    try {
      const { downloadProfessionalInvoicePdf } = await import('../../POS/Sales/invoicePdf')
      await downloadProfessionalInvoicePdf(invoiceModal.model)
      showToast({
        type: 'success',
        title: 'Invoices',
        message: 'Invoice PDF downloaded.',
      })
    } catch (err) {
      showToast({
        type: 'error',
        title: 'Invoices',
        message: err instanceof Error ? err.message : 'Unable to generate invoice PDF.',
      })
    } finally {
      setInvoiceModal((prev) => ({ ...prev, action: '' }))
    }
  }

  function handleOpenPaymentReceipt(payment) {
    if (!payment) return
    setReceiptTarget(payment)
  }

  const effectivePaymentError = invoicesError && !paymentsError
    ? 'Payments cannot be matched because invoices failed to load.'
    : paymentsError

  if (!customerLoading && customerError && !customer) {
    return (
      <div className="c360-dashboard">
        <CustomerProfileHeader
          customer={null}
          loading={false}
          canEdit={false}
          canDelete={false}
          onBack={onBack}
          onEdit={onEdit}
          onDelete={onDelete}
          onRefresh={() => loadCustomer360Data()}
        />

        <section className="c360-card c360-error-state" role="alert">
          <div className="c360-error-state__icon" aria-hidden="true">
            <AlertTriangle size={24} />
          </div>
          <h2>Customer Record Unavailable</h2>
          <p>{customerError}</p>
          <div className="c360-error-state__actions">
            <button type="button" className="c360-btn c360-btn--ghost" onClick={onBack}>
              Back to Customers
            </button>
            <button type="button" className="c360-btn c360-btn--primary" onClick={() => loadCustomer360Data()}>
              Retry
            </button>
          </div>
        </section>
      </div>
    )
  }

  return (
    <div className="c360-dashboard">
      <CustomerProfileHeader
        customer={customer}
        loading={customerLoading}
        canEdit={canEdit}
        canDelete={canDelete}
        onBack={onBack}
        onEdit={onEdit}
        onDelete={onDelete}
        onRefresh={() => loadCustomer360Data()}
      />

      <CustomerFinancialSummary
        financials={financials}
        loading={customerLoading || invoicesLoading}
      />

      <nav className="c360-tabs" role="tablist" aria-label="Customer 360 sections">
        {TABS.map((tab) => {
          const isActive = activeTab === tab.key
          const countLabel = tab.key === 'invoices' && !invoicesLoading && !invoicesError
            ? ` (${customerInvoices.length})`
            : tab.key === 'payments' && !paymentsLoading && !effectivePaymentError
              ? ` (${customerPayments.length})`
              : ''

          return (
            <button
              key={tab.key}
              type="button"
              role="tab"
              aria-selected={isActive}
              className={`c360-tab ${isActive ? 'is-active' : ''}`.trim()}
              onClick={() => setActiveTab(tab.key)}
            >
              <span>{tab.label}{countLabel}</span>
            </button>
          )
        })}
      </nav>

      <div className="c360-tab-panel" role="tabpanel">
        {activeTab === 'overview' ? (
          <CustomerOverview
            invoices={customerInvoices}
            payments={customerPayments}
            invoicesLoading={invoicesLoading}
            paymentsLoading={paymentsLoading || (invoicesLoading && !invoicesError)}
            invoicesError={invoicesError}
            paymentsError={effectivePaymentError}
            onRetry={() => loadCustomer360Data()}
            onSwitchTab={setActiveTab}
            onViewInvoice={handleOpenInvoiceView}
            onViewPayment={handleOpenPaymentReceipt}
          />
        ) : null}

        {activeTab === 'invoices' ? (
          <CustomerInvoices
            invoices={customerInvoices}
            loading={invoicesLoading}
            error={invoicesError}
            onRetry={() => loadCustomer360Data()}
            onViewInvoice={handleOpenInvoiceView}
          />
        ) : null}

        {activeTab === 'payments' ? (
          <CustomerPayments
            payments={customerPayments}
            loading={paymentsLoading || (invoicesLoading && !invoicesError)}
            error={effectivePaymentError}
            onRetry={() => loadCustomer360Data()}
            onViewPayment={handleOpenPaymentReceipt}
          />
        ) : null}

        {activeTab === 'statement' ? (
          <CustomerStatement customer={customer} />
        ) : null}

        {activeTab === 'activity' ? (
          <CustomerActivity
            customer={customer}
            history={history}
            invoices={customerInvoices}
            payments={customerPayments}
            auditLogs={customerAuditLogs}
            loading={historyLoading || invoicesLoading || paymentsLoading}
            error={historyError}
            onRetry={() => loadCustomer360Data()}
          />
        ) : null}
      </div>

      {invoiceModal.open ? (
        <FormModal
          title={invoiceModal.model ? 'Invoice Preview' : invoiceModal.error ? 'Invoice Preview' : 'Loading Preview...'}
          subtitle={invoiceModal.loading ? 'Please wait while we fetch the complete information.' : undefined}
          onClose={() => {
            if (!invoiceModal.loading) {
              setInvoiceModal({ open: false, loading: false, invoice: null, model: null, error: '', action: '' })
            }
          }}
          dialogClassName="c360-invoice-modal"
        >
          {invoiceModal.loading ? (
            <div className="c360-modal-loading">
              <LoaderCircle className="animate-spin" size={30} />
            </div>
          ) : invoiceModal.model ? (
            <div className="c360-invoice-preview">
              <InvoiceDocument model={invoiceModal.model} />
              <div className="c360-invoice-preview__actions">
                <button
                  type="button"
                  className="button button-primary"
                  onClick={handlePrintInvoice}
                  disabled={invoiceModal.action === 'print'}
                >
                  {invoiceModal.action === 'print' ? <LoaderCircle className="animate-spin" size={15} /> : <Printer size={15} />}
                  Print Invoice
                </button>
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={handleDownloadInvoicePdf}
                  disabled={invoiceModal.action === 'pdf'}
                >
                  {invoiceModal.action === 'pdf' ? <LoaderCircle className="animate-spin" size={15} /> : <Download size={15} />}
                  Download PDF
                </button>
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={() => setInvoiceModal({ open: false, loading: false, invoice: null, model: null, error: '', action: '' })}
                >
                  Close
                </button>
              </div>
            </div>
          ) : (
            <div className="c360-inline-state c360-inline-state--error">
              <span>{invoiceModal.error || 'Failed to load invoice details.'}</span>
            </div>
          )}
        </FormModal>
      ) : null}

      {receiptTarget ? (
        <CustomerPaymentReceiptDialog
          payment={receiptTarget}
          invoice={invoiceById.get(String(receiptTarget.invoiceId))}
          allPayments={allPayments}
          businessProfile={businessProfile}
          onClose={() => setReceiptTarget(null)}
          onOpenInvoice={(selectedPayment, linkedInvoice) => {
            setReceiptTarget(null)
            handleOpenInvoiceView(linkedInvoice || { invoiceId: selectedPayment?.invoiceId })
          }}
        />
      ) : null}
    </div>
  )
}
