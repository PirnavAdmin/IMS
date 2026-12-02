import { useCallback, useEffect, useMemo, useState } from 'react'
import { createPortal } from 'react-dom'
import { useNavigate, useSearchParams } from 'react-router-dom'
import {
  AlertCircle,
  ArrowRightLeft,
  Check,
  CheckCircle2,
  Clock,
  Download,
  Eye,
  FileText,
  LoaderCircle,
  Mail,
  Pencil,
  Plus,
  Printer,
  ReceiptText,
  RefreshCw,
  Trash2,
  TrendingUp,
  UserRound,
} from 'lucide-react'
import {
  deleteInvoice,
  deleteProformaInvoice,
  getInvoiceById,
  getInvoiceCompanyProfile,
  getInvoices,
  getProformaInvoiceById,
  getProformaInvoices,
  sendInvoiceEmail,
} from '../../../api/businessApi'
import { showToast } from '../../../components/common/toast'
import { ActionMenu, DataTable, FilterBar, StatusBadge } from '../../../components/erp'
import FormModal from '../../../layouts/FormModal'
import { useAuth } from '../../../hooks/useAuth'
import { formatCurrency, formatDate } from '../../../utils/helpers'
import InvoiceDocument from './InvoiceDocument'
import {
  buildInvoiceDocumentModel,
  validateInvoiceDocumentModel,
} from './invoiceDocumentModel'
import './Sales.css'

export const INVOICE_WORKFLOW_UPDATED_EVENT = 'ims:invoice-workflow-updated'
const PRODUCT_CATALOG_UPDATED_EVENT = 'ims:product-catalog-updated'

function getInvoiceRowKey(invoice) {
  return String(invoice?.id ?? invoice?.invoiceId ?? invoice?.invoiceNumber ?? '')
}

function getStatusKey(status, balanceAmount = 0, dueDate = '') {
  const normalizedStatus = String(status || '').trim().toLowerCase()
  const isOverdue =
    Number(balanceAmount) > 0 &&
    dueDate &&
    new Date(`${dueDate}T23:59:59`) < new Date()

  if (isOverdue) return 'overdue'
  if (normalizedStatus.includes('unpaid')) return 'unpaid'
  if (normalizedStatus.includes('partial')) return 'partial'
  if (normalizedStatus.includes('paid')) return 'paid'
  return 'unpaid'
}

function getStatusLabel(status, balanceAmount, dueDate) {
  const statusKey = getStatusKey(status, balanceAmount, dueDate)
  const labels = {
    paid: 'Paid',
    partial: 'Partial',
    overdue: 'Overdue',
    unpaid: 'Unpaid',
  }

  return labels[statusKey]
}

function InvoiceStatusBadge({ status, balanceAmount, dueDate }) {
  return <StatusBadge status={getStatusLabel(status, balanceAmount, dueDate)} />
}

export default function Sales({ customers = [] }) {
  const { hasPermission } = useAuth()
  const navigate = useNavigate()
  const [searchParams, setSearchParams] = useSearchParams()
  const activeTab = searchParams.get('tab') === 'proforma' ? 'proforma' : 'sales'

  const [invoices, setInvoices] = useState([])
  const [proformaInvoices, setProformaInvoices] = useState([])
  const [selectedInvoiceIds, setSelectedInvoiceIds] = useState([])
  const [isLoading, setIsLoading] = useState(true)
  const [isProformaLoading, setIsProformaLoading] = useState(true)
  const [error, setError] = useState('')
  const [proformaError, setProformaError] = useState('')
  const [deleteTarget, setDeleteTarget] = useState(null)
  const [deleteProformaTarget, setDeleteProformaTarget] = useState(null)
  const [actionId, setActionId] = useState('')
  const [detailsTarget, setDetailsTarget] = useState(null)
  const [detailsLoading, setDetailsLoading] = useState(false)
  const [detailedInvoice, setDetailedInvoice] = useState(null)
  const [detailDocumentModel, setDetailDocumentModel] = useState(null)

  const [statusFilter, setStatusFilter] = useState('all')
  const [proformaStatusFilter, setProformaStatusFilter] = useState('all')

  const canCreate = hasPermission('sales', 'create') || hasPermission('accounting', 'create')
  const canEdit = hasPermission('sales', 'edit') || hasPermission('accounting', 'edit') || canCreate
  const canDelete = hasPermission('sales', 'delete') || hasPermission('accounting', 'delete')

  function handleTabChange(tabKey) {
    setSelectedInvoiceIds([])
    if (tabKey === 'proforma') {
      setSearchParams({ tab: 'proforma' }, { replace: true })
    } else {
      setSearchParams({}, { replace: true })
    }
  }

  const loadProformaWorkspace = useCallback(async ({ silent = false } = {}) => {
    if (!silent) {
      setIsProformaLoading(true)
    }
    setProformaError('')
    try {
      const response = await getProformaInvoices()
      if (response.success) {
        setProformaInvoices(response.data ?? [])
      } else {
        setProformaInvoices([])
        setProformaError(response.error || 'Unable to load proforma invoices.')
      }
    } catch (err) {
      setProformaError(err instanceof Error ? err.message : 'Unable to load proforma invoices.')
    } finally {
      setIsProformaLoading(false)
    }
  }, [])

  const loadInvoiceWorkspace = useCallback(async ({ silent = false } = {}) => {
    if (!silent) {
      setIsLoading(true)
    }

    setError('')

    try {
      const response = await getInvoices()

      if (response.success) {
        const rawList = response.data ?? []
        const enrichedList = await Promise.all(
          rawList.map(async (inv) => {
            const id = inv.invoiceId || inv.id
            if (id) {
              try {
                const detailRes = await getInvoiceById(id)
                if (detailRes.success && detailRes.data) {
                  return {
                    ...inv,
                    ...detailRes.data,
                    items: detailRes.data.items || [],
                    itemCount: detailRes.data.items?.length || detailRes.data.itemCount || inv.itemCount || 1,
                  }
                }
              } catch {
                // fallback to inv if detail fetch fails
              }
            }
            return inv
          })
        )
        setInvoices(enrichedList)
      } else {
        setInvoices([])
        setError(response.error || 'Unable to load invoice workspace.')
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to load invoice workspace.')
    } finally {
      setIsLoading(false)
    }
  }, [])

  useEffect(() => {
    loadInvoiceWorkspace()
    loadProformaWorkspace()
  }, [loadInvoiceWorkspace, loadProformaWorkspace])

  const summary = useMemo(() => {
    const totalValue = invoices.reduce(
      (sum, invoice) => sum + Number(invoice.totalAmount || 0),
      0,
    )
    const paidValue = invoices.reduce(
      (sum, invoice) => sum + Number(invoice.paidAmount || 0),
      0,
    )
    const balanceValue = invoices.reduce(
      (sum, invoice) => sum + Number(invoice.balanceAmount || 0),
      0,
    )
    const overdueCount = invoices.filter((invoice) =>
      getStatusKey(invoice.status, invoice.balanceAmount, invoice.dueDate) === 'overdue',
    ).length

    return {
      total: invoices.length,
      totalValue,
      paidValue,
      balanceValue,
      overdueCount,
    }
  }, [invoices])

  const selectedInvoices = useMemo(() => {
    const selectedSet = new Set(selectedInvoiceIds.map(String))
    return invoices.filter((invoice) => selectedSet.has(getInvoiceRowKey(invoice)))
  }, [invoices, selectedInvoiceIds])

  const tableInvoices = useMemo(
    () => invoices.map((invoice, index) => ({
      ...invoice,
      __rowKey: getInvoiceRowKey(invoice) || `invoice-${index}`,
    })),
    [invoices],
  )

  const filteredInvoices = useMemo(() => {
    if (statusFilter === 'all') {
      return tableInvoices
    }
    return tableInvoices.filter((invoice) => {
      const key = getStatusKey(invoice.status, invoice.balanceAmount, invoice.dueDate)
      return key === statusFilter
    })
  }, [statusFilter, tableInvoices])

  const proformaSummary = useMemo(() => {
    const activeCount = proformaInvoices.filter(
      (item) => String(item.status || '').toLowerCase() !== 'converted',
    ).length
    const convertedCount = proformaInvoices.filter(
      (item) => String(item.status || '').toLowerCase() === 'converted',
    ).length
    const estimatedValue = proformaInvoices.reduce(
      (sum, item) => sum + Number(item.totalAmount || 0),
      0,
    )

    return {
      total: proformaInvoices.length,
      activeCount,
      convertedCount,
      estimatedValue,
    }
  }, [proformaInvoices])

  const tableProformas = useMemo(
    () => proformaInvoices.map((proforma, index) => ({
      ...proforma,
      serialNumber: index + 1,
      __rowKey: `proforma-${proforma.proformaId || proforma.id || index}`,
    })),
    [proformaInvoices],
  )

  const filteredProformas = useMemo(() => {
    if (proformaStatusFilter === 'all') {
      return tableProformas
    }
    return tableProformas.filter(
      (item) => String(item.status || '').trim().toLowerCase() === proformaStatusFilter,
    )
  }, [proformaStatusFilter, tableProformas])

  async function prepareInvoiceDocument(invoice) {
    const isProforma = invoice?.invoiceType === 'PROFORMA'
    const id = isProforma
      ? (invoice.proformaId || invoice.id)
      : (invoice.invoiceId || invoice.id)
    if (!id) {
      throw new Error('Invoice identifier is unavailable. The invoice was not generated.')
    }

    const [invoiceResponse, companyResponse] = await Promise.all([
      isProforma ? getProformaInvoiceById(id) : getInvoiceById(id),
      getInvoiceCompanyProfile(),
    ])

    if (!invoiceResponse.success || !invoiceResponse.data) {
      throw new Error(invoiceResponse.error || 'Unable to load complete invoice data.')
    }

    const fullInvoice = {
      ...invoice,
      ...invoiceResponse.data,
      invoiceType: isProforma ? 'PROFORMA' : (invoiceResponse.data.invoiceType || 'SALES'),
      items: invoiceResponse.data.items?.length
        ? invoiceResponse.data.items
        : invoice.items || [],
    }
    const customer = customers.find(
      (entry) => String(entry.id ?? entry.customerId) === String(fullInvoice.customerId),
    )
    const model = buildInvoiceDocumentModel(fullInvoice, {
      customer,
      companyProfile: companyResponse.success ? companyResponse.data : {},
    })
    const validationError = validateInvoiceDocumentModel(model)

    if (validationError) {
      throw new Error(validationError)
    }

    return { fullInvoice, model }
  }

  async function handleDownloadPdf(invoice) {
    const isProforma = invoice?.invoiceType === 'PROFORMA'
    const id = isProforma ? (invoice.proformaId || invoice.id) : (invoice.invoiceId || invoice.id)
    setActionId(`${isProforma ? 'proforma-pdf' : 'pdf'}-${id}`)

    try {
      const { model } = await prepareInvoiceDocument(invoice)
      const { downloadProfessionalInvoicePdf } = await import('./invoicePdf')
      await downloadProfessionalInvoicePdf(model)
      showToast({
        type: 'success',
        title: isProforma ? 'Proforma Invoices' : 'Invoices',
        message: isProforma ? 'Proforma invoice PDF downloaded.' : 'Invoice PDF downloaded.',
      })
    } catch (err) {
      showToast({
        type: 'error',
        title: isProforma ? 'Proforma Invoices' : 'Invoices',
        message: err instanceof Error ? err.message : 'Unable to generate invoice PDF.',
      })
    } finally {
      setActionId('')
    }
  }

  async function handlePrintInvoice(invoice) {
    const isProforma = invoice?.invoiceType === 'PROFORMA'
    const id = isProforma ? (invoice.proformaId || invoice.id) : (invoice.invoiceId || invoice.id)
    setActionId(`${isProforma ? 'proforma-print' : 'print'}-${id}`)

    try {
      let model = detailDocumentModel
      const currentDetailsId = detailsTarget?.proformaId || detailsTarget?.invoiceId || detailsTarget?.id
      const currentDetailsIsProforma = detailsTarget?.invoiceType === 'PROFORMA'
      if (!model || String(currentDetailsId) !== String(id) || currentDetailsIsProforma !== isProforma) {
        const prepared = await prepareInvoiceDocument(invoice)
        model = prepared.model
      }
      const { printInvoiceDocument } = await import('./invoicePdf')
      await printInvoiceDocument(model)
    } catch (err) {
      showToast({
        type: 'error',
        title: isProforma ? 'Proforma Invoices' : 'Invoices',
        message: err instanceof Error ? err.message : 'Unable to print invoice.',
      })
    } finally {
      setActionId('')
    }
  }

  async function confirmDeleteProforma() {
    if (!deleteProformaTarget) return
    const id = deleteProformaTarget.proformaId || deleteProformaTarget.id
    setActionId(`delete-proforma-${id}`)
    try {
      const response = await deleteProformaInvoice(id)
      if (!response.success) {
        showToast({
          type: 'error',
          title: 'Proforma Invoices',
          message: response.error || 'Proforma invoice could not be deleted.',
        })
        return
      }
      setProformaInvoices((current) =>
        current.filter((item) => String(item.proformaId || item.id) !== String(id)),
      )
      setDeleteProformaTarget(null)
      showToast({
        type: 'success',
        title: 'Proforma Invoices',
        message: 'Proforma invoice deleted successfully.',
      })
    } finally {
      setActionId('')
    }
  }

  function handleConvertProforma(proforma) {
    const id = proforma?.proformaId || proforma?.id
    if (!id) return
    if (String(proforma.status || '').toLowerCase() === 'converted' || proforma.convertedInvoiceId) {
      showToast({
        type: 'warning',
        title: 'Proforma Invoices',
        message: 'This proforma invoice has already been converted to a Sales Invoice.',
      })
      return
    }
    navigate(`/pos/sales/create?convertProformaId=${id}`)
  }

  async function handleSendEmail(invoice) {
    const id = invoice.invoiceId || invoice.id
    setActionId(`email-${id}`)

    try {
      const response = await sendInvoiceEmail(id)

      showToast({
        type: response.success ? 'success' : 'error',
        title: 'Invoices',
        message: response.message || response.error || 'Unable to send invoice email.',
      })
    } finally {
      setActionId('')
    }
  }

  async function confirmDeleteInvoice() {
    if (!deleteTarget) {
      return
    }

    const targets = deleteTarget.invoices || [deleteTarget]
    const ids = targets.map((invoice) => invoice.invoiceId || invoice.id)
    setActionId(deleteTarget.invoices ? 'delete-selected' : `delete-${ids[0]}`)

    try {
      const responses = await Promise.all(ids.map((id) => deleteInvoice(id)))
      const failedResponse = responses.find((response) => !response.success)

      if (failedResponse) {
        showToast({
          type: 'error',
          title: 'Invoices',
          message: failedResponse.error || 'One or more invoices could not be deleted.',
        })
        await loadInvoiceWorkspace({ silent: true })
        return
      }

      const deletedIds = new Set(ids.map(String))
      setInvoices((currentValue) =>
        currentValue.filter((invoice) =>
          !deletedIds.has(String(invoice.invoiceId || invoice.id))),
      )
      setSelectedInvoiceIds([])
      setDeleteTarget(null)
      window.dispatchEvent(new CustomEvent(INVOICE_WORKFLOW_UPDATED_EVENT))
      showToast({
        type: 'success',
        title: 'Invoices',
        message: targets.length === 1
          ? 'Invoice deleted successfully.'
          : `${targets.length} invoices deleted successfully.`,
      })
    } finally {
      setActionId('')
    }
  }

  async function handleViewDetails(invoice) {
    setDetailsTarget(invoice)
    setDetailsLoading(true)
    setDetailedInvoice(null)
    setDetailDocumentModel(null)
    try {
      const { fullInvoice, model } = await prepareInvoiceDocument(invoice)
      setDetailedInvoice(fullInvoice)
      setDetailDocumentModel(model)
    } catch (err) {
      showToast({
        type: 'error',
        title: 'Invoices',
        message: err instanceof Error ? err.message : 'Unable to load invoice details.',
      })
      setDetailsTarget(null)
    } finally {
      setDetailsLoading(false)
    }
  }

  const invoiceColumns = [
    {
      key: 'invoiceNumber',
      label: 'Invoice',
      sortable: true,
      mobilePrimary: true,
      tableWidth: 250,
      style: { width: 250, minWidth: 230 },
      headerStyle: { width: 250, minWidth: 230 },
      searchValue: (invoice) =>
        `${invoice.invoiceNumber || invoice.invoiceId || invoice.id} ${invoice.customerName || invoice.customer || ''} ${invoice.status || ''}`,
      render: (invoice) => {
        const id = invoice.invoiceId || invoice.id

        return (
          <div className="sales-page__invoice-cell">
            <ReceiptText size={16} className="sales-page__invoice-icon" />
            <div>
              <button
                type="button"
                className="sales-page__invoice-link"
                onClick={(e) => {
                  e.stopPropagation()
                  handleViewDetails(invoice)
                }}
                title="View Invoice Details"
              >
                {invoice.invoiceNumber || `INV-${id}`}
              </button>
              {invoice.dueDate ? <span>Due {formatDate(invoice.dueDate)}</span> : null}
            </div>
          </div>
        )
      },
    },
    {
      key: 'customerName',
      label: 'Customer',
      sortable: true,
      tableWidth: 170,
      style: { width: 170, minWidth: 150 },
      headerStyle: { width: 170, minWidth: 150 },
      searchValue: (invoice) => invoice.customerName || invoice.customer || '',
      render: (invoice) => (
        <div className="sales-page__customer-cell">
          <UserRound size={15} />
          <span style={{ whiteSpace: 'nowrap' }}>{invoice.customerName || invoice.customer || 'No customer'}</span>
        </div>
      ),
    },
    {
      key: 'invoiceDate',
      label: 'Date',
      sortable: true,
      tableWidth: 170,
      style: { width: 170, minWidth: 150 },
      headerStyle: { width: 170, minWidth: 150 },
      sortValue: (invoice) => new Date(invoice.invoiceDate || 0).getTime() || 0,
      render: (invoice) => (
        <span style={{ whiteSpace: 'nowrap', fontWeight: 600 }}>
          {invoice.invoiceDate ? formatDate(invoice.invoiceDate) : 'Not set'}
        </span>
      ),
    },
    {
      key: 'itemCount',
      label: 'Items',
      sortable: true,
      tableWidth: 90,
      style: { width: 90, minWidth: 80, textAlign: 'center' },
      headerStyle: { width: 90, minWidth: 80, textAlign: 'center' },
      render: (invoice) => (
        <span style={{ display: 'inline-block', width: '100%', textAlign: 'center', fontWeight: 600 }}>
          {invoice.items?.length ? invoice.items.length : (invoice.itemCount || 1)}
        </span>
      ),
    },
    {
      key: 'totalAmount',
      label: 'Total',
      sortable: true,
      tableWidth: 120,
      style: { width: 120, minWidth: 110 },
      headerStyle: { width: 120, minWidth: 110 },
      sortValue: (invoice) => Number(invoice.totalAmount || 0),
      render: (invoice) => (
        <strong style={{ whiteSpace: 'nowrap', fontWeight: 600 }}>
          {formatCurrency(invoice.totalAmount)}
        </strong>
      ),
    },
    {
      key: 'paidAmount',
      label: 'Paid',
      sortable: true,
      tableWidth: 150,
      style: { width: 150, minWidth: 140 },
      headerStyle: { width: 150, minWidth: 140 },
      sortValue: (invoice) => Number(invoice.paidAmount || 0),
      render: (invoice) => (
        <div className="sales-page__money-stack">
          <strong style={{ whiteSpace: 'nowrap' }}>{formatCurrency(invoice.paidAmount)}</strong>
          <span style={{ whiteSpace: 'nowrap' }}>Balance {formatCurrency(invoice.balanceAmount)}</span>
        </div>
      ),
    },
    {
      key: 'paymentMethod',
      label: 'Payment Method',
      sortable: true,
      tableWidth: 140,
      style: { width: 140, minWidth: 120 },
      headerStyle: { width: 140, minWidth: 120 },
      render: (invoice) => (
        <span style={{ fontWeight: 600 }}>
          {invoice.paymentMethod || 'N/A'}
        </span>
      ),
    },
    {
      key: 'status',
      label: 'Status',
      sortable: true,
      mobileStatus: true,
      tableWidth: 110,
      style: { width: 110, minWidth: 100 },
      headerStyle: { width: 110, minWidth: 100 },
      render: (invoice) => (
        <InvoiceStatusBadge
          status={invoice.status}
          balanceAmount={invoice.balanceAmount}
          dueDate={invoice.dueDate}
        />
      ),
    },
    {
      key: 'actions',
      label: 'Actions',
      searchable: false,
      hideable: false,
      className: 'sales-page__col-actions',
      tableWidth: 80,
      style: { width: 80, minWidth: 70, maxWidth: 80 },
      headerStyle: { width: 80, minWidth: 70, maxWidth: 80 },
      render: (invoice) => {
        const id = invoice.invoiceId || invoice.id

        return (
          <ActionMenu
            iconOnly
            label={`Actions for ${invoice.invoiceNumber || id}`}
            actions={[
              {
                key: 'details',
                label: 'View Details',
                icon: Eye,
                onClick: () => handleViewDetails(invoice),
              },
              {
                key: 'pdf',
                label: actionId === `pdf-${id}` ? 'Downloading...' : 'Download PDF',
                icon: actionId === `pdf-${id}` ? LoaderCircle : Download,
                disabled: actionId === `pdf-${id}`,
                onClick: () => handleDownloadPdf(invoice),
              },
              {
                key: 'print',
                label: actionId === `print-${id}` ? 'Preparing print...' : 'Print Invoice',
                icon: actionId === `print-${id}` ? LoaderCircle : Printer,
                disabled: actionId === `print-${id}`,
                onClick: () => handlePrintInvoice(invoice),
              },
              {
                key: 'email',
                label: actionId === `email-${id}` ? 'Sending...' : 'Send Email',
                icon: actionId === `email-${id}` ? LoaderCircle : Mail,
                disabled: actionId === `email-${id}`,
                onClick: () => handleSendEmail(invoice),
              },
              canDelete ? {
                key: 'delete',
                label: 'Delete',
                icon: Trash2,
                variant: 'danger',
                disabled: actionId === `delete-${id}`,
                onClick: () => setDeleteTarget(invoice),
              } : null,
            ]}
          />
        )
      },
    },
  ]

  const proformaColumns = [
    {
      key: 'serialNumber',
      label: 'S.No.',
      sortable: false,
      tableWidth: 72,
      style: { width: 72, minWidth: 64, textAlign: 'center' },
      headerStyle: { width: 72, minWidth: 64, textAlign: 'center' },
      render: (proforma, _index, sNo) => (
        <span style={{ display: 'inline-block', width: '100%', textAlign: 'center', fontWeight: 600, color: '#475569' }}>
          {sNo ?? proforma.serialNumber}
        </span>
      ),
    },
    {
      key: 'proformaDate',
      label: 'Date',
      sortable: true,
      tableWidth: 150,
      style: { width: 150, minWidth: 130 },
      headerStyle: { width: 150, minWidth: 130 },
      sortValue: (proforma) => new Date(proforma.proformaDate || 0).getTime() || 0,
      render: (proforma) => (
        <span style={{ whiteSpace: 'nowrap', fontWeight: 600 }}>
          {proforma.proformaDate ? formatDate(proforma.proformaDate) : 'Not set'}
        </span>
      ),
    },
    {
      key: 'customerName',
      label: 'Customer Name',
      sortable: true,
      mobilePrimary: true,
      tableWidth: 220,
      style: { width: 220, minWidth: 180 },
      headerStyle: { width: 220, minWidth: 180 },
      searchValue: (proforma) => `${proforma.customerName || ''} ${proforma.customerMobile || ''} ${proforma.status || ''}`,
      render: (proforma) => (
        <div className="sales-page__customer-cell">
          <UserRound size={15} />
          <button
            type="button"
            className="sales-page__invoice-link"
            onClick={(e) => {
              e.stopPropagation()
              handleViewDetails(proforma)
            }}
            title="View Proforma Details"
          >
            {proforma.customerName || 'No customer'}
          </button>
        </div>
      ),
    },
    {
      key: 'customerMobile',
      label: 'Mobile Number',
      sortable: true,
      tableWidth: 150,
      style: { width: 150, minWidth: 130 },
      headerStyle: { width: 150, minWidth: 130 },
      searchValue: (proforma) => proforma.customerMobile || '',
      render: (proforma) => (
        <span style={{ whiteSpace: 'nowrap', fontWeight: 500 }}>
          {proforma.customerMobile || '—'}
        </span>
      ),
    },
    {
      key: 'itemCount',
      label: 'Total Items',
      sortable: true,
      tableWidth: 110,
      style: { width: 110, minWidth: 95, textAlign: 'center' },
      headerStyle: { width: 110, minWidth: 95, textAlign: 'center' },
      render: (proforma) => (
        <span style={{ display: 'inline-block', width: '100%', textAlign: 'center', fontWeight: 600 }}>
          {proforma.items?.length ? proforma.items.length : (proforma.itemCount || 1)}
        </span>
      ),
    },
    {
      key: 'totalAmount',
      label: 'Total Amount',
      sortable: true,
      tableWidth: 140,
      style: { width: 140, minWidth: 120 },
      headerStyle: { width: 140, minWidth: 120 },
      sortValue: (proforma) => Number(proforma.totalAmount || 0),
      render: (proforma) => (
        <strong style={{ whiteSpace: 'nowrap', fontWeight: 600 }}>
          {formatCurrency(proforma.totalAmount)}
        </strong>
      ),
    },
    {
      key: 'status',
      label: 'Status',
      sortable: true,
      mobileStatus: true,
      tableWidth: 130,
      style: { width: 130, minWidth: 115 },
      headerStyle: { width: 130, minWidth: 115 },
      render: (proforma) => {
        const isConverted = String(proforma.status || '').toLowerCase() === 'converted'
        return (
          <StatusBadge
            status={isConverted ? 'Converted' : (proforma.status || 'Active')}
            type={isConverted ? 'info' : 'draft'}
          />
        )
      },
    },
    {
      key: 'actions',
      label: 'Actions',
      searchable: false,
      hideable: false,
      className: 'sales-page__col-actions',
      tableWidth: 80,
      style: { width: 80, minWidth: 70, maxWidth: 80 },
      headerStyle: { width: 80, minWidth: 70, maxWidth: 80 },
      render: (proforma) => {
        const id = proforma.proformaId || proforma.id
        const isConverted = String(proforma.status || '').toLowerCase() === 'converted' || Boolean(proforma.convertedInvoiceId)

        return (
          <ActionMenu
            iconOnly
            label={`Actions for ${proforma.customerName || 'Proforma'}`}
            actions={[
              {
                key: 'view',
                label: 'View',
                icon: Eye,
                onClick: () => handleViewDetails(proforma),
              },
              canEdit ? {
                key: 'edit',
                label: isConverted ? 'Edit (Converted)' : 'Edit',
                icon: Pencil,
                disabled: isConverted,
                onClick: () => navigate(`/pos/sales/create?proformaId=${id}`),
              } : null,
              {
                key: 'print',
                label: actionId === `proforma-print-${id}` ? 'Preparing print...' : 'Print',
                icon: actionId === `proforma-print-${id}` ? LoaderCircle : Printer,
                disabled: actionId === `proforma-print-${id}`,
                onClick: () => handlePrintInvoice(proforma),
              },
              {
                key: 'pdf',
                label: actionId === `proforma-pdf-${id}` ? 'Downloading...' : 'Download PDF',
                icon: actionId === `proforma-pdf-${id}` ? LoaderCircle : Download,
                disabled: actionId === `proforma-pdf-${id}`,
                onClick: () => handleDownloadPdf(proforma),
              },
              canCreate ? {
                key: 'convert',
                label: isConverted ? 'Already Converted' : 'Convert to Sales Invoice',
                icon: ArrowRightLeft,
                disabled: isConverted,
                onClick: () => handleConvertProforma(proforma),
              } : null,
              canDelete ? {
                key: 'delete',
                label: 'Delete',
                icon: Trash2,
                variant: 'danger',
                disabled: isConverted || actionId === `delete-proforma-${id}`,
                onClick: () => setDeleteProformaTarget(proforma),
              } : null,
            ]}
          />
        )
      },
    },
  ]

  const activeError = activeTab === 'proforma' ? proformaError : error
  const activeLoading = activeTab === 'proforma' ? isProformaLoading : isLoading
  const isDetailProforma = detailedInvoice?.invoiceType === 'PROFORMA'
  const detailId = detailedInvoice?.proformaId || detailedInvoice?.invoiceId || detailedInvoice?.id
  const isDetailConverted = isDetailProforma && (
    String(detailedInvoice?.status || '').toLowerCase() === 'converted' ||
    Boolean(detailedInvoice?.convertedInvoiceId)
  )

  return (
    <div className="page sales-page">
      <header className="sales-page__compact-header" aria-label="Sales invoice summary">
        <div className="sales-page__compact-main">
          <h1>Sales</h1>
          {activeTab === 'sales' ? (
            <div className="sales-page__metrics" aria-label="Invoice metrics">
              <span className="sales-page__metric sales-page__metric--success">
                <FileText size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{summary.total}</strong>
                <span className="sales-page__metric-label">Invoices</span>
              </span>
              <span className="sales-page__metric sales-page__metric--info">
                <TrendingUp size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{formatCurrency(summary.totalValue)}</strong>
                <span className="sales-page__metric-label">Sales</span>
              </span>
              <span className="sales-page__metric sales-page__metric--value">
                <CheckCircle2 size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{formatCurrency(summary.paidValue)}</strong>
                <span className="sales-page__metric-label">Paid</span>
              </span>
              <span className="sales-page__metric sales-page__metric--warning" title="Balance">
                <Clock size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{formatCurrency(summary.balanceValue)}</strong>
                <span className="sales-page__metric-label">Balance</span>
              </span>
            </div>
          ) : (
            <div className="sales-page__metrics" aria-label="Proforma invoice metrics">
              <span className="sales-page__metric sales-page__metric--success">
                <FileText size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{proformaSummary.total}</strong>
                <span className="sales-page__metric-label">Proformas</span>
              </span>
              <span className="sales-page__metric sales-page__metric--info">
                <Clock size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{proformaSummary.activeCount}</strong>
                <span className="sales-page__metric-label">Active</span>
              </span>
              <span className="sales-page__metric sales-page__metric--value">
                <CheckCircle2 size={13} className="sales-page__metric-icon" aria-hidden="true" />
                <strong className="sales-page__metric-count">{proformaSummary.convertedCount}</strong>
                <span className="sales-page__metric-label">Converted</span>
              </span>
            </div>
          )}
        </div>
        {canCreate ? (
          <button
            type="button"
            className="button button-primary sales-page__add-button"
            onClick={() => navigate('/pos/sales/create')}
          >
            <Plus size={16} />
            Create Invoice
          </button>
        ) : null}
      </header>

      <div className="sales-page__tabs" role="tablist" aria-label="Invoice type tabs">
        <button
          type="button"
          role="tab"
          aria-selected={activeTab === 'sales'}
          className={`sales-page__tab${activeTab === 'sales' ? ' is-active' : ''}`}
          onClick={() => handleTabChange('sales')}
        >
          <ReceiptText size={14} aria-hidden="true" />
          <span>Sales Invoices</span>
          <span className="sales-page__tab-count">{invoices.length}</span>
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={activeTab === 'proforma'}
          className={`sales-page__tab${activeTab === 'proforma' ? ' is-active' : ''}`}
          onClick={() => handleTabChange('proforma')}
        >
          <FileText size={14} aria-hidden="true" />
          <span>Proforma Invoices</span>
          <span className="sales-page__tab-count">{proformaInvoices.length}</span>
        </button>
      </div>

      {activeError ? (
        <div className="message-box message-box--error page-error-banner sales-page__error-banner" role="alert">
          <div className="sales-page__error-content">
            <AlertCircle size={18} className="sales-page__error-icon" aria-hidden="true" />
            <span className="sales-page__error-text">{activeError}</span>
          </div>
          <button
            type="button"
            className="button button-secondary sales-page__error-retry-button"
            onClick={() => (activeTab === 'proforma' ? loadProformaWorkspace() : loadInvoiceWorkspace())}
            disabled={activeLoading}
          >
            <RefreshCw size={14} className={activeLoading ? 'animate-spin' : ''} />
            Retry
          </button>
        </div>
      ) : null}

      <div className="card sales-page__table-card">
        {activeTab === 'sales' ? (
          <DataTable
            key="sales-invoices-table"
            className="sales-page__table"
            rows={filteredInvoices}
            columns={invoiceColumns}
            loading={isLoading}
            defaultPageSize={20}
            defaultSortKey="invoiceDate"
            defaultSortDirection="desc"
            splitToolbar
            onRowClick={(invoice) => handleViewDetails(invoice)}
            showSearch={true}
            searchPlaceholder="Search sales by invoice, customer, or status"
            toolbarContent={selectedInvoices.length === 0 ? (
              <FilterBar className="sales-page__toolbar-actions">
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={() => loadInvoiceWorkspace()}
                  disabled={isLoading}
                >
                  <RefreshCw size={15} className={isLoading ? 'animate-spin' : ''} />
                  Refresh
                </button>
              </FilterBar>
            ) : null}
            filterContent={selectedInvoices.length === 0 ? (
              <div className="sales-page__filters">
                <div className="sales-page__status-filter">
                  <select
                    value={statusFilter}
                    onChange={(e) => setStatusFilter(e.target.value)}
                    aria-label="Filter by status"
                  >
                    <option value="all">All statuses</option>
                    <option value="paid">Paid</option>
                    <option value="partial">Partial</option>
                    <option value="unpaid">Unpaid</option>
                    <option value="overdue">Overdue</option>
                  </select>
                </div>
              </div>
            ) : (
              <FilterBar className="sales-page__selection-actions" ariaLabel="Selected invoice actions">
                <div className="sales-selection-summary" aria-live="polite">
                  <Check size={15} />
                  <strong>{selectedInvoices.length} selected</strong>
                </div>
                <button
                  type="button"
                  className="button button-secondary sales-page__selection-button"
                  onClick={async () => {
                    for (const invoice of selectedInvoices) {
                      await handleDownloadPdf(invoice)
                    }
                  }}
                  disabled={Boolean(actionId)}
                >
                  <Download size={15} />
                  PDFs
                </button>
                <button
                  type="button"
                  className="button button-secondary sales-page__selection-button"
                  onClick={async () => {
                    for (const invoice of selectedInvoices) {
                      await handleSendEmail(invoice)
                    }
                  }}
                  disabled={Boolean(actionId)}
                >
                  <Mail size={15} />
                  Email
                </button>
                {canDelete ? (
                  <button
                    type="button"
                    className="button button-secondary sales-page__selection-button sales-page__selection-button--danger"
                    onClick={() => setDeleteTarget({ invoices: selectedInvoices })}
                    disabled={Boolean(actionId)}
                  >
                    <Trash2 size={15} />
                    Delete
                  </button>
                ) : null}
              </FilterBar>
            )}
            columnStorageKey="ims.sales.visibleColumns.compact.v3"
            defaultVisibleColumnKeys={['invoiceNumber', 'customerName', 'invoiceDate', 'itemCount', 'totalAmount', 'paidAmount', 'paymentMethod', 'status', 'actions']}
            fitExplicitColumnsToContainer
            enableRowSelection
            hideSelectionSummary
            selectedRowKeys={selectedInvoiceIds}
            onSelectionChange={setSelectedInvoiceIds}
            keyField="__rowKey"
            emptyMessage="No invoices available."
          />
        ) : (
          <DataTable
            key="proforma-invoices-table"
            className="sales-page__table"
            rows={filteredProformas}
            columns={proformaColumns}
            loading={isProformaLoading}
            defaultPageSize={20}
            defaultSortKey="proformaDate"
            defaultSortDirection="desc"
            splitToolbar
            onRowClick={(proforma) => handleViewDetails(proforma)}
            showSearch={true}
            searchPlaceholder="Search proforma by customer, mobile, or status"
            toolbarContent={(
              <FilterBar className="sales-page__toolbar-actions">
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={() => loadProformaWorkspace()}
                  disabled={isProformaLoading}
                >
                  <RefreshCw size={15} className={isProformaLoading ? 'animate-spin' : ''} />
                  Refresh
                </button>
              </FilterBar>
            )}
            filterContent={(
              <div className="sales-page__filters">
                <div className="sales-page__status-filter">
                  <select
                    value={proformaStatusFilter}
                    onChange={(e) => setProformaStatusFilter(e.target.value)}
                    aria-label="Filter proforma by status"
                  >
                    <option value="all">All statuses</option>
                    <option value="active">Active</option>
                    <option value="converted">Converted</option>
                  </select>
                </div>
              </div>
            )}
            columnStorageKey="ims.proformaInvoices.visibleColumns.v1"
            defaultVisibleColumnKeys={['serialNumber', 'proformaDate', 'customerName', 'customerMobile', 'itemCount', 'totalAmount', 'status', 'actions']}
            fitExplicitColumnsToContainer
            keyField="__rowKey"
            emptyMessage="No proforma invoices available."
          />
        )}
      </div>



      {deleteTarget ? (
        <FormModal
          title="Delete Invoice"
          onClose={() => (actionId ? undefined : setDeleteTarget(null))}
          dialogClassName="sales-page__confirm-dialog"
        >
          <div className="sales-page__confirm-content">
            <div className="sales-page__confirm-icon">
              <AlertCircle size={22} />
            </div>
            <div>
              <h3>
                {deleteTarget.invoices
                  ? `${deleteTarget.invoices.length} selected invoices`
                  : deleteTarget.invoiceNumber || `Invoice ${deleteTarget.id}`}
              </h3>
              <p>
                {deleteTarget.invoices
                  ? 'This removes the selected invoice records and reverses their recorded stock deductions.'
                  : 'This removes the invoice record and reverses the stock deduction recorded for it.'}
              </p>
            </div>
          </div>
          <div className="button-row sales-page__confirm-actions">
            <button className="button button-cancel button-secondary"
              type="button"
              onClick={() => setDeleteTarget(null)}
              disabled={Boolean(actionId)}
            >
              Cancel
            </button>
            <button
              type="button"
              className="button button-danger"
              onClick={confirmDeleteInvoice}
              disabled={Boolean(actionId)}
            >
              {actionId ? <LoaderCircle size={16} className="animate-spin" /> : <Trash2 size={16} />}
              {deleteTarget.invoices ? 'Delete Invoices' : 'Delete Invoice'}
            </button>
          </div>
        </FormModal>
      ) : null}

      {deleteProformaTarget ? (
        <FormModal
          title="Delete Proforma Invoice"
          onClose={() => (actionId ? undefined : setDeleteProformaTarget(null))}
          dialogClassName="sales-page__confirm-dialog"
        >
          <div className="sales-page__confirm-content">
            <div className="sales-page__confirm-icon">
              <AlertCircle size={22} />
            </div>
            <div>
              <h3>{deleteProformaTarget.customerName || 'Proforma Invoice'}</h3>
              <p>
                This removes the proforma estimation record ({formatCurrency(deleteProformaTarget.totalAmount)}). Stock, sales, and financial records will not be affected.
              </p>
            </div>
          </div>
          <div className="button-row sales-page__confirm-actions">
            <button
              className="button button-cancel button-secondary"
              type="button"
              onClick={() => setDeleteProformaTarget(null)}
              disabled={Boolean(actionId)}
            >
              Cancel
            </button>
            <button
              type="button"
              className="button button-danger"
              onClick={confirmDeleteProforma}
              disabled={Boolean(actionId)}
            >
              {actionId ? <LoaderCircle size={16} className="animate-spin" /> : <Trash2 size={16} />}
              Delete Proforma
            </button>
          </div>
        </FormModal>
      ) : null}

      {detailsTarget ? (
        <FormModal
          title={detailedInvoice ? (isDetailProforma ? 'Proforma Invoice Preview' : 'Invoice Preview') : 'Loading Preview...'}
          subtitle={detailedInvoice ? undefined : 'Please wait while we fetch the complete information.'}
          onClose={() => {
            if (!detailsLoading) {
              setDetailsTarget(null)
              setDetailedInvoice(null)
              setDetailDocumentModel(null)
            }
          }}
          dialogClassName="invoice-details-modal"
        >
          {detailsLoading ? (
            <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', minHeight: '200px' }}>
              <LoaderCircle className="animate-spin" size={32} style={{ color: '#059669' }} />
            </div>
          ) : detailedInvoice && detailDocumentModel ? (
            <div className="invoice-details">
              <InvoiceDocument model={detailDocumentModel} />

              <div className="invoice-details__actions">
                <button
                  type="button"
                  className="button button-primary"
                  onClick={() => handlePrintInvoice(detailedInvoice)}
                  disabled={actionId === `${isDetailProforma ? 'proforma-print' : 'print'}-${detailId}`}
                >
                  {actionId === `${isDetailProforma ? 'proforma-print' : 'print'}-${detailId}` ? <LoaderCircle className="animate-spin" size={15} /> : <Printer size={15} />}
                  {isDetailProforma ? 'Print Proforma' : 'Print Invoice'}
                </button>
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={() => handleDownloadPdf(detailedInvoice)}
                  disabled={actionId === `${isDetailProforma ? 'proforma-pdf' : 'pdf'}-${detailId}`}
                >
                  {actionId === `${isDetailProforma ? 'proforma-pdf' : 'pdf'}-${detailId}` ? <LoaderCircle className="animate-spin" size={15} /> : <Download size={15} />}
                  Download PDF
                </button>
                {isDetailProforma && canCreate && !isDetailConverted ? (
                  <button
                    type="button"
                    className="button button-secondary"
                    onClick={() => {
                      setDetailsTarget(null)
                      handleConvertProforma(detailedInvoice)
                    }}
                  >
                    <ArrowRightLeft size={15} />
                    Convert to Sales Invoice
                  </button>
                ) : null}
                {!isDetailProforma ? (
                  <button
                    type="button"
                    className="button button-secondary"
                    onClick={() => handleSendEmail(detailedInvoice)}
                    disabled={actionId === `email-${detailId}`}
                  >
                    {actionId === `email-${detailId}` ? <LoaderCircle className="animate-spin" size={15} /> : <Mail size={15} />}
                    Send Email
                  </button>
                ) : null}
                <button
                  type="button"
                  className="button button-secondary"
                  onClick={() => {
                    setDetailsTarget(null)
                    setDetailedInvoice(null)
                    setDetailDocumentModel(null)
                  }}
                >
                  Close
                </button>
              </div>
            </div>
          ) : (
            <p style={{ textAlign: 'center', margin: '20px 0' }}>Failed to load invoice details.</p>
          )}
        </FormModal>
      ) : null}
    </div>
  )
}
