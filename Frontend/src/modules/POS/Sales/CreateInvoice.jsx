import { useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import {
  Plus,
  Trash2,
  LoaderCircle,
  Building2,
  User,
  Calendar,
  Layers,
  ChevronDown,
  X,
  UserPlus,
} from 'lucide-react'
import { createInvoice, getInvoices, getBusinessDetails, getInvoiceCompanyProfile } from '../../../api/businessApi'
import { getCustomers, createCustomer, updateCustomer, CUSTOMER_DATA_UPDATED_EVENT, invalidateCustomerCache } from '../../../api/customersApi'
import { getWarehouses } from '../../../api/warehousesApi'
import { showToast } from '../../../components/common/toast'
import DatePicker from '../../../components/DatePicker'
import { DEFAULT_WAREHOUSES, formatCurrency, getToday } from '../../../utils/helpers'

const defaultItem = {
  productId: '',
  description: '',
  hsn: '',
  uom: '',
  quantity: '',
  unitPrice: '0',
  discount: '0',
  tax: '18',
}

export const MAX_BILLING_ADDRESS_LENGTH = 250

function convertNumberToWords(amount) {
  if (amount === 0) return 'Zero Rupees Only'

  const singleDigits = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine']
  const doubleDigits = ['Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen']
  const tensPlace = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety']

  function convertLessThanThousand(num) {
    let str = ''
    if (num >= 100) {
      str += singleDigits[Math.floor(num / 100)] + ' Hundred '
      num %= 100
    }
    if (num >= 10 && num < 20) {
      str += doubleDigits[num - 10] + ' '
    } else {
      if (num >= 20) {
        str += tensPlace[Math.floor(num / 10)] + ' '
        num %= 10
      }
      if (num > 0) {
        str += singleDigits[num] + ' '
      }
    }
    return str.trim()
  }

  function convertWholeNumber(num) {
    if (num === 0) return 'Zero'
    let str = ''
    if (num >= 10000000) {
      str += convertLessThanThousand(Math.floor(num / 10000000)) + ' Crore '
      num %= 10000000
    }
    if (num >= 100000) {
      str += convertLessThanThousand(Math.floor(num / 100000)) + ' Lakh '
      num %= 100000
    }
    if (num >= 1000) {
      str += convertLessThanThousand(Math.floor(num / 1000)) + ' Thousand '
      num %= 1000
    }
    if (num > 0) {
      str += convertLessThanThousand(num)
    }
    return str.trim()
  }

  const roundedAmount = Math.round(amount * 100) / 100
  const rupees = Math.floor(roundedAmount)
  const paise = Math.round((roundedAmount - rupees) * 100)

  let result = ''
  if (rupees > 0) {
    result += convertWholeNumber(rupees) + ' Rupees'
  }
  if (paise > 0) {
    if (rupees > 0) {
      result += ' and '
    }
    result += convertWholeNumber(paise) + ' Paise'
  }

  if (result) {
    return result + ' Only'
  }
  return 'Zero Rupees Only'
}

function generateInvoiceNumber(invoices = []) {
  const today = new Date()
  const yyyy = today.getFullYear()
  const mm = String(today.getMonth() + 1).padStart(2, '0')
  const dd = String(today.getDate()).padStart(2, '0')
  const dateString = `${yyyy}${mm}${dd}`

  const prefix = `INV-${dateString}-`
  
  let maxSeq = 0
  invoices.forEach((inv) => {
    const num = inv.invoiceNumber || inv.invoiceNo || ''
    if (num.startsWith(prefix)) {
      const parts = num.split(prefix)
      if (parts.length > 1) {
        const seq = parseInt(parts[1], 10)
        if (!Number.isNaN(seq) && seq > maxSeq) {
          maxSeq = seq
        }
      }
    }
  })

  const nextSeq = String(maxSeq + 1).padStart(3, '0')
  return `${prefix}${nextSeq}`
}

function getCustomerBillingAddress(customer) {
  if (!customer) return ''
  if (typeof customer.address === 'string' && customer.address.trim()) {
    return customer.address.trim()
  }
  if (Array.isArray(customer.addresses) && customer.addresses.length > 0) {
    const billing =
      customer.addresses.find(
        (a) =>
          String(a.addressType || a.type || '').toLowerCase() === 'billing',
      ) || customer.addresses[0]

    const parts = [
      billing.addressLine || billing.addressLine1 || billing.street,
      billing.city,
      billing.state,
      billing.postalCode || billing.zipCode || billing.pincode,
    ].filter(Boolean)

    if (parts.length > 0) return parts.join(', ')
  }
  const fallback = [customer.city, customer.state, customer.postalCode || customer.pincode]
    .filter(Boolean)
    .join(', ')
  return fallback || ''
}

function CustomerCombobox({
  customers = [],
  value = '',
  onChange,
  onSelect,
  onClear,
  disabled = false,
  error = '',
}) {
  const [isOpen, setIsOpen] = useState(false)
  const containerRef = useRef(null)

  useEffect(() => {
    function handleClickOutside(event) {
      if (containerRef.current && !containerRef.current.contains(event.target)) {
        setIsOpen(false)
      }
    }
    if (isOpen) {
      document.addEventListener('mousedown', handleClickOutside)
    }
    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
    }
  }, [isOpen])

  const searchTerms = (value || '').trim().toLowerCase()

  const filteredCustomers = useMemo(() => {
    if (!Array.isArray(customers) || customers.length === 0) return []
    if (!searchTerms) return customers.slice(0, 50)
    return customers
      .filter((c) => {
        const name = String(c.name || '').toLowerCase()
        const phone = String(c.phone || c.mobile || '').replace(/\D/g, '')
        const email = String(c.email || '').toLowerCase()
        return name.includes(searchTerms) || phone.includes(searchTerms) || email.includes(searchTerms)
      })
      .slice(0, 50)
  }, [customers, searchTerms])

  const hasExactMatch = useMemo(() => {
    if (!searchTerms || !Array.isArray(customers)) return false
    return customers.some((c) => String(c.name || '').trim().toLowerCase() === searchTerms)
  }, [customers, searchTerms])

  function handleSelectCustomer(customer) {
    onSelect(customer)
    setIsOpen(false)
  }

  return (
    <div ref={containerRef} style={{ position: 'relative', width: '100%' }}>
      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
        <input
          type="text"
          placeholder="Select previous customer or type new name..."
          value={value}
          onChange={(e) => {
            onChange(e.target.value)
            setIsOpen(true)
          }}
          onClick={() => {
            if (!disabled) setIsOpen(true)
          }}
          disabled={disabled}
          style={{
            width: '100%',
            paddingRight: value ? '56px' : '32px',
            borderColor: error ? '#ef4444' : undefined,
          }}
        />
        <div
          style={{
            position: 'absolute',
            right: '8px',
            display: 'flex',
            alignItems: 'center',
            gap: '4px',
          }}
        >
          {value && !disabled && (
            <button
              type="button"
              onClick={(e) => {
                e.preventDefault()
                e.stopPropagation()
                onClear()
              }}
              style={{
                background: 'none',
                border: 'none',
                padding: '2px',
                cursor: 'pointer',
                color: '#94a3b8',
                display: 'flex',
                alignItems: 'center',
              }}
              title="Clear customer details"
            >
              <X size={16} />
            </button>
          )}
          <button
            type="button"
            onClick={(e) => {
              e.preventDefault()
              e.stopPropagation()
              setIsOpen((prev) => !prev)
            }}
            disabled={disabled}
            style={{
              background: 'none',
              border: 'none',
              padding: '2px',
              cursor: 'pointer',
              color: '#64748b',
              display: 'flex',
              alignItems: 'center',
            }}
            title="Toggle customer dropdown"
          >
            <ChevronDown
              size={18}
              style={{
                transform: isOpen ? 'rotate(180deg)' : 'none',
                transition: 'transform 0.2s',
              }}
            />
          </button>
        </div>
      </div>

      {isOpen && !disabled && (
        <div
          style={{
            position: 'absolute',
            top: 'calc(100% + 4px)',
            left: 0,
            right: 0,
            zIndex: 60,
            backgroundColor: '#ffffff',
            border: '1px solid #cbd5e1',
            borderRadius: '6px',
            boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05)',
            maxHeight: '260px',
            overflowY: 'auto',
          }}
        >
          {/* Option to use typed text as new customer */}
          {searchTerms && !hasExactMatch && (
            <div
              onMouseDown={(e) => {
                e.preventDefault()
                e.stopPropagation()
                setIsOpen(false)
              }}
              onClick={(e) => {
                e.preventDefault()
                e.stopPropagation()
                setIsOpen(false)
              }}
              style={{
                padding: '10px 14px',
                borderBottom: '1px solid #e2e8f0',
                cursor: 'pointer',
                backgroundColor: '#f0f9ff',
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                color: '#0369a1',
                fontSize: '13px',
                fontWeight: 500,
              }}
            >
              <UserPlus size={16} style={{ color: '#0284c7', flexShrink: 0 }} />
              <span>Use <strong>"{value}"</strong> as new customer</span>
            </div>
          )}

          {filteredCustomers.length > 0 ? (
            <div>
              <div
                style={{
                  padding: '6px 14px',
                  fontSize: '11px',
                  fontWeight: 600,
                  textTransform: 'uppercase',
                  letterSpacing: '0.05em',
                  color: '#64748b',
                  backgroundColor: '#f8fafc',
                  borderBottom: '1px solid #f1f5f9',
                }}
              >
                Previous Customers ({filteredCustomers.length})
              </div>
              {filteredCustomers.map((customer, idx) => {
                const phone = customer.phone || customer.mobile || ''
                const address = getCustomerBillingAddress(customer)
                return (
                  <div
                    key={customer.id || customer.customerId || idx}
                    onMouseDown={(e) => {
                      e.preventDefault()
                      e.stopPropagation()
                      handleSelectCustomer(customer)
                    }}
                    onClick={(e) => {
                      e.preventDefault()
                      e.stopPropagation()
                      handleSelectCustomer(customer)
                    }}
                    style={{
                      padding: '9px 14px',
                      cursor: 'pointer',
                      borderBottom: '1px solid #f8fafc',
                      transition: 'background-color 0.15s',
                    }}
                    onMouseEnter={(e) => (e.currentTarget.style.backgroundColor = '#f1f5f9')}
                    onMouseLeave={(e) => (e.currentTarget.style.backgroundColor = 'transparent')}
                  >
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <span style={{ fontWeight: 600, fontSize: '13.5px', color: '#0f172a' }}>
                        {customer.name}
                      </span>
                      {phone && (
                        <span
                          style={{
                            fontSize: '12px',
                            color: '#0369a1',
                            fontWeight: 500,
                            background: '#e0f2fe',
                            padding: '2px 8px',
                            borderRadius: '4px',
                          }}
                        >
                          {phone}
                        </span>
                      )}
                    </div>
                    {address && (
                      <div
                        style={{
                          fontSize: '12px',
                          color: '#64748b',
                          marginTop: '2px',
                          whiteSpace: 'nowrap',
                          overflow: 'hidden',
                          textOverflow: 'ellipsis',
                        }}
                      >
                        {address}
                      </div>
                    )}
                  </div>
                )
              })}
            </div>
          ) : (
            <div style={{ padding: '14px', textAlign: 'center', color: '#64748b', fontSize: '13px' }}>
              No previous customers found matching "{value}".<br />
              <span style={{ fontSize: '12px', color: '#0284c7' }}>You can directly enter details below for this customer.</span>
            </div>
          )}
        </div>
      )}
    </div>
  )
}

function buildInitialDraft(initialInvoiceNo) {
  return {
    customerId: null,
    customerName: '',
    customerMobile: '',
    billingAddress: '',
    warehouseId: 'all',
    invoiceNo: initialInvoiceNo || `INV-${new Date().getFullYear()}-${String(new Date().getMonth() + 1).padStart(2, '0')}-${String(Math.floor(1000 + Math.random() * 9000))}`,
    invoiceDate: getToday(),
    dueDate: '',
    paymentMethod: '',
    notes: '',
    paidAmount: '',
    items: [{ ...defaultItem }],
  }
}

function toNumber(value) {
  const num = parseFloat(value)
  return Number.isNaN(num) ? 0 : num
}

function toApiId(value, _type) {
  const num = parseInt(value, 10)
  return Number.isNaN(num) ? null : num
}

function InvoiceForm({
  products,
  warehouses: propWarehouses = [],
  customers = [],
  onSubmit,
  onCancel,
  isSubmitting,
  initialInvoiceNo,
}) {
  const [draft, setDraft] = useState(() => buildInitialDraft(initialInvoiceNo))
  const [errors, setErrors] = useState({})
  const [formError, setFormError] = useState('')
  const [warehousesList, setWarehousesList] = useState(propWarehouses)

  const [businessDetails, setBusinessDetails] = useState({
    businessName: '',
    businessOwnerName: '',
    businessMobile: '',
    businessEmail: '',
    businessAddress: '',
    gstNumber: '',
  })
  const [loadingBusiness, setLoadingBusiness] = useState(true)

  useEffect(() => {
    if (initialInvoiceNo) {
      setDraft((prev) => ({ ...prev, invoiceNo: initialInvoiceNo }))
    }
  }, [initialInvoiceNo])

  useEffect(() => {
    async function fetchBusiness() {
      try {
        setLoadingBusiness(true)

        // Prioritize cached business details so UI is instantaneous and clean
        const cached = JSON.parse(localStorage.getItem('imsBusinessDetails') || '{}')
        if (cached && (cached.businessName || cached.companyName)) {
          setBusinessDetails({
            businessName: cached.businessName || cached.companyName || '',
            businessOwnerName: cached.businessOwnerName || cached.ownerName || '',
            businessMobile: cached.businessMobile || cached.companyPhone || '',
            businessEmail: cached.businessEmail || cached.companyEmail || '',
            businessAddress: cached.businessAddress || cached.companyAddress || '',
            gstNumber: cached.gstNumber || cached.companyGstin || '',
          })
          setLoadingBusiness(false)
          return
        }

        const res = await getBusinessDetails()
        if (res && res.success && res.data) {
          setBusinessDetails(res.data)
        }
      } catch (err) {
        console.warn('Unable to load business details from network, using local fallback:', err)
      } finally {
        setLoadingBusiness(false)
      }
    }
    fetchBusiness()
  }, [])

  useEffect(() => {
    if (Array.isArray(propWarehouses) && propWarehouses.length > 0) {
      setWarehousesList(propWarehouses)
      return
    }
    async function fetchWarehouses() {
      try {
        const res = await getWarehouses()
        if (res && res.success && Array.isArray(res.data) && res.data.length > 0) {
          setWarehousesList(res.data)
        } else {
          setWarehousesList(DEFAULT_WAREHOUSES)
        }
      } catch {
        setWarehousesList(DEFAULT_WAREHOUSES)
      }
    }
    fetchWarehouses()
  }, [propWarehouses])

  const productOptions = useMemo(
    () => products,
    [products]
  )

  const calculatedTotals = useMemo(() => {
    let subTotal = 0
    let totalDiscount = 0
    let totalTax = 0

    const mappedItems = draft.items.map((item) => {
      const qty = toNumber(item.quantity)
      const price = toNumber(item.unitPrice)
      const discPercent = toNumber(item.discount)
      const taxPercent = toNumber(item.tax)

      const gross = qty * price
      const discAmount = gross * (discPercent / 100)
      const taxable = gross - discAmount
      const taxAmount = taxable * (taxPercent / 100)
      const rowAmount = taxable + taxAmount

      return {
        ...item,
        gross,
        discAmount,
        taxAmount,
        rowAmount,
      }
    })

    for (const item of mappedItems) {
      subTotal += item.gross
      totalDiscount += item.discAmount
      totalTax += item.taxAmount
    }

    const grandTotal = subTotal - totalDiscount + totalTax

    return {
      items: mappedItems,
      subTotal,
      totalDiscount,
      totalTax,
      grandTotal,
    }
  }, [draft.items])

  const amountInWords = useMemo(() => {
    return convertNumberToWords(calculatedTotals.grandTotal)
  }, [calculatedTotals.grandTotal])

  const amountPaid = Math.min(
    Math.max(0, toNumber(draft.paidAmount)),
    calculatedTotals.grandTotal,
  )
  const balanceDue = Math.max(0, calculatedTotals.grandTotal - amountPaid)

  function updateField(name, value) {
    setDraft((currentValue) => ({
      ...currentValue,
      [name]: value,
    }))

    setErrors((currentValue) => ({
      ...currentValue,
      [name]: '',
    }))
    setFormError('')
  }

  function handleSelectCustomer(customer) {
    if (!customer) return
    const customerPhone = (customer.phone || customer.mobile || '').replace(/\D/g, '').slice(0, 10)
    const customerAddress = getCustomerBillingAddress(customer).slice(0, MAX_BILLING_ADDRESS_LENGTH)

    setDraft((currentValue) => ({
      ...currentValue,
      customerId: customer.id || customer.customerId || null,
      customerName: customer.name || '',
      customerMobile: customerPhone,
      billingAddress: customerAddress,
    }))

    setErrors((currentValue) => ({
      ...currentValue,
      customerName: '',
      customerMobile: '',
      billingAddress: '',
    }))
    setFormError('')
  }

  function handleCustomerNameChange(name) {
    setDraft((currentValue) => ({
      ...currentValue,
      customerName: name,
      customerId: null,
    }))

    setErrors((currentValue) => ({
      ...currentValue,
      customerName: '',
    }))
    setFormError('')
  }

  function handleClearCustomer() {
    setDraft((currentValue) => ({
      ...currentValue,
      customerId: null,
      customerName: '',
      customerMobile: '',
      billingAddress: '',
    }))

    setErrors((currentValue) => ({
      ...currentValue,
      customerName: '',
      customerMobile: '',
      billingAddress: '',
    }))
    setFormError('')
  }

  function handleInvoiceDateChange(event) {
    const invoiceDate = event.target.value
    setDraft((currentValue) => {
      const nextDueDate = (currentValue.dueDate && invoiceDate && currentValue.dueDate < invoiceDate)
        ? invoiceDate
        : currentValue.dueDate

      return {
        ...currentValue,
        invoiceDate,
        dueDate: nextDueDate,
      }
    })
    setErrors((currentValue) => ({
      ...currentValue,
      invoiceDate: '',
      dueDate: '',
    }))
    setFormError('')
  }

  function handleDueDateChange(event) {
    const dueDate = event.target.value
    setDraft((currentValue) => ({
      ...currentValue,
      dueDate,
    }))
    setErrors((currentValue) => ({
      ...currentValue,
      dueDate: dueDate && currentValue.invoiceDate && dueDate < currentValue.invoiceDate
        ? 'Due Date cannot be earlier than Invoice Date.'
        : '',
    }))
    setFormError('')
  }

  function handleItemProductChange(index, productId) {
    const product = productOptions.find((p) => String(p.id) === String(productId))

    setDraft((currentValue) => {
      const updatedItems = [...currentValue.items]
      const actualUnitPrice = product?.price ? String(product.price) : '0'

      updatedItems[index] = {
        ...updatedItems[index],
        productId,
        description: product?.description || product?.name || '',
        uom: product?.unit || 'Nos',
        unitPrice: actualUnitPrice,
        hsn: product ? '84713010' : '',
      }
      return {
        ...currentValue,
        items: updatedItems,
      }
    })

    setErrors((currentValue) => ({
      ...currentValue,
      [`item_${index}_productId`]: '',
      [`item_${index}_quantity`]: '',
      [`item_${index}_unitPrice`]: '',
    }))
    setFormError('')
  }

  function handleItemFieldChange(index, field, value) {
    setDraft((currentValue) => {
      const updatedItems = [...currentValue.items]
      updatedItems[index] = {
        ...updatedItems[index],
        [field]: value,
      }
      return {
        ...currentValue,
        items: updatedItems,
      }
    })

    setErrors((currentValue) => ({
      ...currentValue,
      [`item_${index}_${field}`]: '',
    }))
    setFormError('')
  }

  function handleAddItem() {
    setDraft((currentValue) => ({
      ...currentValue,
      items: [...currentValue.items, { ...defaultItem }],
    }))
    setFormError('')
  }

  function handleDeleteItem(index) {
    setDraft((currentValue) => {
      let updatedItems = [...currentValue.items]
      if (updatedItems.length <= 1) {
        updatedItems = [{ ...defaultItem }]
      } else {
        updatedItems.splice(index, 1)
      }
      return {
        ...currentValue,
        items: updatedItems,
      }
    })
    setFormError('')
  }

  function handleClearAll() {
    setDraft((currentValue) => ({
      ...currentValue,
      items: [{ ...defaultItem }],
    }))
    setFormError('')
  }

  function validate() {
    const nextErrors = {}

    if (!draft.customerName || !draft.customerName.trim()) {
      nextErrors.customerName = 'Customer Name is required.'
    }

    const cleanMobile = (draft.customerMobile || '').replace(/\D/g, '')
    if (!cleanMobile || cleanMobile.length < 10) {
      nextErrors.customerMobile = 'Valid 10-digit mobile number is required.'
    }

    if (!draft.billingAddress || !draft.billingAddress.trim()) {
      nextErrors.billingAddress = 'Billing Address is required.'
    }

    if (!draft.invoiceNo) {
      nextErrors.invoiceNo = 'Invoice number is required.'
    }

    if (!draft.invoiceDate) {
      nextErrors.invoiceDate = 'Invoice date is required.'
    } else if (draft.invoiceDate > getToday()) {
      nextErrors.invoiceDate = 'Invoice date cannot be in the future.'
    }

    if (draft.dueDate && draft.invoiceDate && draft.dueDate < draft.invoiceDate) {
      nextErrors.dueDate = 'Due Date cannot be earlier than Invoice Date.'
    }

    const enteredPaidAmount = toNumber(draft.paidAmount)
    if (enteredPaidAmount < 0) {
      nextErrors.paidAmount = 'Paid amount cannot be negative.'
    } else if (enteredPaidAmount > calculatedTotals.grandTotal) {
      nextErrors.paidAmount = 'Paid amount cannot exceed the grand total.'
    }

    if (enteredPaidAmount > 0 && !draft.paymentMethod) {
      nextErrors.paymentMethod = 'Please select a payment type.'
    }

    if (draft.items.length === 0 || (draft.items.length === 1 && !draft.items[0].productId)) {
      setFormError('At least one item is required.')
      return false
    }

    draft.items.forEach((item, index) => {
      if (!item.productId) {
        nextErrors[`item_${index}_productId`] = 'Product is required.'
      }

      const qty = toNumber(item.quantity)
      const price = toNumber(item.unitPrice)

      if (qty <= 0) {
        nextErrors[`item_${index}_quantity`] = 'Qty must be > 0.'
      }

      if (price < 0) {
        nextErrors[`item_${index}_unitPrice`] = 'Price cannot be negative.'
      }

      const product = productOptions.find((p) => String(p.id) === String(item.productId))
      if (product && Number(product.stock) > 0 && qty > Number(product.stock)) {
        nextErrors[`item_${index}_quantity`] = `Only ${product.stock} unit${Number(product.stock) === 1 ? '' : 's'} available.`
      }
    })

    setErrors(nextErrors)
    const isValid = Object.keys(nextErrors).length === 0
    if (!isValid) {
      setFormError('Please correct the highlighted validation errors.')
    }
    return isValid
  }

  async function handleSubmit(event) {
    event.preventDefault()
    setFormError('')

    if (!validate()) {
      return
    }

    try {
      const response = await onSubmit({
        customerId: draft.customerId || null,
        customerName: draft.customerName.trim(),
        customerMobile: draft.customerMobile.trim(),
        billingAddress: draft.billingAddress.trim().slice(0, MAX_BILLING_ADDRESS_LENGTH),
        warehouseId: draft.warehouseId !== 'all' ? toApiId(draft.warehouseId, 'Warehouse') : null,
        invoiceNumber: draft.invoiceNo || null,
        invoiceDate: draft.invoiceDate || null,
        dueDate: draft.dueDate || null,
        paidAmount: amountPaid,
        paymentMethod: draft.paymentMethod || 'Cash',
        notes: draft.notes || null,
        businessName: businessDetails.businessName || null,
        businessOwnerName: businessDetails.businessOwnerName || null,
        businessMobile: businessDetails.businessMobile || null,
        businessEmail: businessDetails.businessEmail || null,
        businessAddress: businessDetails.businessAddress || null,
        businessGstNumber: businessDetails.gstNumber || null,
        items: calculatedTotals.items.map((item) => {
          const qty = toNumber(item.quantity)
          const baseUnitPrice = toNumber(item.unitPrice)
          const disc = toNumber(item.discount)
          const tax = toNumber(item.tax)
          const gross = qty * baseUnitPrice
          const discAmount = gross * (disc / 100)
          const taxable = gross - discAmount
          const taxAmount = taxable * (tax / 100)
          const lineTotal = taxable + taxAmount

          const product = productOptions.find((p) => String(p.id) === String(item.productId))

          return {
            productId: toApiId(item.productId, 'Product'),
            productName: product?.name || item.description || 'Product Item',
            productSku: product?.sku || '',
            variantId: null,
            quantity: qty,
            unitPrice: baseUnitPrice,
            price: baseUnitPrice,
            discountPercent: disc,
            discountAmount: discAmount,
            taxPercent: tax,
            taxAmount: taxAmount,
            lineTotal: lineTotal,
            total: lineTotal,
            unit: item.uom || product?.unit || 'Nos',
            hsn: item.hsn || '',
          }
        }),
      })

      if (!response?.success) {
        setFormError(response?.error || 'Invoice could not be saved.')
      }
    } catch (error) {
      setFormError(error instanceof Error ? error.message : 'Invoice could not be saved.')
    }
  }

  return (
    <form className="invoice-form" onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {formError ? (
        <div className="message-box message-box--error page-error-banner" role="alert">
          <span>{formError}</span>
        </div>
      ) : null}

      {/* ============================================================ */}
      {/* 1. INVOICE INFORMATION */}
      {/* ============================================================ */}
      <div className="invoice-form__single-header-card">
        <div className="invoice-form__single-header-top">
          <h3>Invoice Information</h3>
        </div>

        <div className="invoice-form__single-header-grid" style={{ gridTemplateColumns: 'repeat(3, minmax(0, 1fr))' }}>
          {/* Invoice Number (Auto-generated & Read-only) */}
          <label className="field">
            <span>Invoice Number <span className="required-asterisk">*</span></span>
            <input
              type="text"
              value={draft.invoiceNo}
              readOnly
              disabled
              style={{
                backgroundColor: '#f8fafc',
                cursor: 'not-allowed',
                color: '#1e293b',
                fontWeight: 600,
                border: '1px solid #cbd5e1',
              }}
              title="Invoice number is automatically generated and read-only"
            />
          </label>

          {/* Invoice Date (Current date by default & Editable) */}
          <DatePicker
            id="invoice-date"
            name="invoiceDate"
            label="Invoice Date *"
            value={draft.invoiceDate}
            onChange={handleInvoiceDateChange}
            disabled={isSubmitting}
            error={errors.invoiceDate}
          />

          {/* Warehouse (Independently selectable) */}
          <label className="field">
            <span>Warehouse</span>
            <select
              value={draft.warehouseId || 'all'}
              onChange={(e) => updateField('warehouseId', e.target.value)}
              disabled={isSubmitting}
            >
              <option value="all">All Warehouses</option>
              {warehousesList.map((wh) => {
                const wId = String(wh.id ?? wh.warehouseId ?? wh.WarehouseId ?? '')
                const wName = wh.name ?? wh.warehouseName ?? wh.Name ?? `Warehouse #${wId}`
                return (
                  <option key={wId} value={wId}>
                    {wName}
                  </option>
                )
              })}
            </select>
          </label>
        </div>
      </div>

      {/* ============================================================ */}
      {/* 2 & 3. FROM – BUSINESS DETAILS & BILL TO – CUSTOMER DETAILS (Side by Side) */}
      {/* ============================================================ */}
      <div className="invoice-form__parties-row">
        {/* FROM – BUSINESS DETAILS */}
        <div className="invoice-form__single-header-card" style={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
          <div className="invoice-form__single-header-top" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <h3>From – Business Details</h3>
              <span style={{ fontSize: '12px', color: '#64748b' }}>Centrally managed in Settings &bull; Read-only</span>
            </div>
          </div>

          {loadingBusiness ? (
            <div style={{ padding: '16px 0', fontSize: '13px', color: '#64748b', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <LoaderCircle className="animate-spin" size={16} /> Loading business details...
            </div>
          ) : (
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '12px', flex: 1 }}>
              <div className="field">
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Shop / Business Name</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', fontWeight: 600, color: '#0f172a' }}>
                  {businessDetails.businessName || '—'}
                </div>
              </div>

              <div className="field">
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Owner Name</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', color: '#334155' }}>
                  {businessDetails.businessOwnerName || '—'}
                </div>
              </div>

              <div className="field">
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Business Mobile</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', color: '#334155' }}>
                  {businessDetails.businessMobile || '—'}
                </div>
              </div>

              <div className="field">
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>GST Number</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', color: '#334155' }}>
                  {businessDetails.gstNumber || 'N/A'}
                </div>
              </div>

              <div className="field" style={{ gridColumn: 'span 2' }}>
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Business Email Address</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', color: '#334155' }}>
                  {businessDetails.businessEmail || '—'}
                </div>
              </div>

              <div className="field" style={{ gridColumn: 'span 2' }}>
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Business Address</span>
                <div style={{ padding: '8px 12px', background: '#f8fafc', border: '1px solid #e2e8f0', borderRadius: '6px', fontSize: '13px', color: '#334155', minHeight: '68px', whiteSpace: 'pre-line' }}>
                  {businessDetails.businessAddress || '—'}
                </div>
              </div>
            </div>
          )}
        </div>

        {/* BILL TO – CUSTOMER DETAILS */}
        <div className="invoice-form__single-header-card" style={{ height: '100%', display: 'flex', flexDirection: 'column' }}>
          <div className="invoice-form__single-header-top" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div>
              <h3>Bill To – Customer Details</h3>
              <span style={{ fontSize: '12px', color: '#64748b' }}>
                Select previous customer or type new details
              </span>
            </div>
            {draft.customerId ? (
              <span style={{ fontSize: '11px', color: '#059669', background: '#d1fae5', padding: '3px 8px', borderRadius: '12px', fontWeight: 600 }}>
                &bull; Customer #{draft.customerId}
              </span>
            ) : draft.customerName?.trim() ? (
              <span style={{ fontSize: '11px', color: '#0284c7', background: '#e0f2fe', padding: '3px 8px', borderRadius: '12px', fontWeight: 600 }}>
                &bull; New Customer
              </span>
            ) : null}
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '12px', flex: 1 }}>
            {/* Customer Name with Combobox */}
            <div className={`field ${errors.customerName ? 'field--error' : ''}`} style={{ gridColumn: 'span 1' }}>
              <span>Customer Name <span className="required-asterisk">*</span></span>
              <CustomerCombobox
                customers={customers}
                value={draft.customerName}
                onChange={handleCustomerNameChange}
                onSelect={handleSelectCustomer}
                onClear={handleClearCustomer}
                disabled={isSubmitting}
                error={errors.customerName}
              />
              {errors.customerName ? <span className="field-error">{errors.customerName}</span> : null}
            </div>

            {/* Customer Mobile Number */}
            <label className={`field ${errors.customerMobile ? 'field--error' : ''}`} style={{ gridColumn: 'span 1' }}>
              <span>Customer Mobile Number <span className="required-asterisk">*</span></span>
              <input
                type="tel"
                maxLength={10}
                placeholder="Enter 10-digit mobile"
                value={draft.customerMobile}
                onChange={(e) => updateField('customerMobile', e.target.value.replace(/\D/g, '').slice(0, 10))}
                disabled={isSubmitting}
              />
              {errors.customerMobile ? <span className="field-error">{errors.customerMobile}</span> : null}
            </label>

            {/* Billing Address */}
            <div style={{ gridColumn: 'span 2' }}>
              <label className={`field ${errors.billingAddress ? 'field--error' : ''}`} style={{ marginBottom: 0 }}>
                <span>Billing Address <span className="required-asterisk">*</span></span>
                <textarea
                  placeholder="Enter complete billing address"
                  maxLength={MAX_BILLING_ADDRESS_LENGTH}
                  value={draft.billingAddress}
                  onChange={(e) => updateField('billingAddress', e.target.value.slice(0, MAX_BILLING_ADDRESS_LENGTH))}
                  disabled={isSubmitting}
                  style={{
                    minHeight: '68px',
                    resize: 'vertical',
                    fontSize: '13px',
                    padding: '8px 10px',
                    border: errors.billingAddress ? '1px solid #ef4444' : '1px solid #cbd5e1',
                    borderRadius: '4px',
                    width: '100%',
                  }}
                />
                <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: '4px' }}>
                  {errors.billingAddress ? <span className="field-error">{errors.billingAddress}</span> : <span />}
                  <span style={{ fontSize: '11px', color: '#64748b' }}>
                    {draft.billingAddress?.length || 0} / {MAX_BILLING_ADDRESS_LENGTH} chars
                  </span>
                </div>
              </label>
            </div>

            {/* Notes */}
            <div style={{ gridColumn: 'span 2' }}>
              <label className="field" style={{ marginBottom: 0 }}>
                <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>Notes (optional)</span>
                <textarea
                  placeholder="Enter notes or instructions for this invoice"
                  value={draft.notes}
                  onChange={(e) => updateField('notes', e.target.value)}
                  disabled={isSubmitting}
                  style={{
                    minHeight: '48px',
                    resize: 'vertical',
                    fontSize: '13px',
                    padding: '8px 10px',
                    border: '1px solid #cbd5e1',
                    borderRadius: '4px',
                    width: '100%',
                  }}
                />
              </label>
            </div>
          </div>
        </div>
      </div>

      {/* ============================================================ */}
      {/* 4. PRODUCT / ITEM DETAILS */}
      {/* ============================================================ */}
      <div className="invoice-form__items-section-header">
        <h3>Product / Item Details</h3>
        <div className="invoice-form__actions-header">
          <button
            type="button"
            className="invoice-form__action-btn-outline invoice-form__action-btn-outline--clear"
            onClick={handleClearAll}
            disabled={isSubmitting}
          >
            <Trash2 size={14} /> Clear All
          </button>
        </div>
      </div>

      <div className="invoice-form__table-container">
        <table className="invoice-form__items-table">
          <thead>
            <tr>
              <th style={{ width: '40px', textAlign: 'center' }}>Slno</th>
              <th style={{ width: '220px' }}>Item <span className="required-asterisk">*</span></th>
              <th style={{ width: '70px', textAlign: 'center' }}>Qty <span className="required-asterisk">*</span></th>
              <th style={{ width: '110px', textAlign: 'right' }}>Unit Price (₹) <span className="required-asterisk">*</span></th>
              <th style={{ width: '85px', textAlign: 'center' }}>Discount (%)</th>
              <th style={{ width: '80px', textAlign: 'center' }}>Tax (%)</th>
              <th style={{ width: '120px', textAlign: 'right' }}>Amount (₹)</th>
              <th style={{ width: '80px', textAlign: 'center' }}>Action</th>
            </tr>
          </thead>
          <tbody>
            {calculatedTotals.items.map((item, index) => (
              <tr key={index}>
                <td className="invoice-form__cell-center">{index + 1}</td>
                <td>
                  <select
                    value={item.productId}
                    onChange={(e) => handleItemProductChange(index, e.target.value)}
                    disabled={isSubmitting}
                    style={{
                      border: errors[`item_${index}_productId`] ? '1px solid #ef4444' : '1px solid #cbd5e1',
                    }}
                  >
                    <option value="">Select product</option>
                    {productOptions.map((p) => (
                      <option key={p.id} value={p.id}>
                        {p.name}
                      </option>
                    ))}
                  </select>
                </td>
                <td>
                  <input
                    type="number"
                    min="1"
                    value={item.quantity}
                    onChange={(e) => handleItemFieldChange(index, 'quantity', e.target.value)}
                    disabled={isSubmitting}
                    className="invoice-form__input--center"
                    style={{
                      border: errors[`item_${index}_quantity`] ? '1px solid #ef4444' : '1px solid #cbd5e1',
                    }}
                  />
                </td>
                <td>
                  <input
                    type="number"
                    min="0"
                    step="0.01"
                    value={item.unitPrice}
                    onChange={(e) => handleItemFieldChange(index, 'unitPrice', e.target.value)}
                    disabled={isSubmitting}
                    className="invoice-form__input--right"
                    style={{
                      border: errors[`item_${index}_unitPrice`] ? '1px solid #ef4444' : '1px solid #cbd5e1',
                    }}
                  />
                </td>
                <td>
                  <input
                    type="number"
                    min="0"
                    max="100"
                    step="0.1"
                    value={item.discount}
                    onChange={(e) => handleItemFieldChange(index, 'discount', e.target.value)}
                    disabled={isSubmitting}
                    className="invoice-form__input--center"
                  />
                </td>
                <td>
                  <input
                    type="number"
                    min="0"
                    max="100"
                    step="0.1"
                    value={item.tax}
                    onChange={(e) => handleItemFieldChange(index, 'tax', e.target.value)}
                    disabled={isSubmitting}
                    className="invoice-form__input--center"
                  />
                </td>
                <td className="invoice-form__cell--right">
                  {formatCurrency(item.rowAmount || 0)}
                </td>
                <td className="invoice-form__cell--center">
                  <div className="invoice-form__row-actions">
                    <button
                      type="button"
                      className="invoice-form__row-action-btn invoice-form__row-action-btn--delete"
                      onClick={() => handleDeleteItem(index)}
                      disabled={isSubmitting}
                      title="Delete Row"
                    >
                      <Trash2 size={14} />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <div>
        <button
          type="button"
          className="invoice-form__action-btn-outline invoice-form__action-btn-outline--add"
          onClick={handleAddItem}
          disabled={isSubmitting}
        >
          <Plus size={14} /> Add Item
        </button>
      </div>

      {/* ============================================================ */}
      {/* 5. INVOICE SUMMARY */}
      {/* ============================================================ */}
      <div
        className="invoice-form__bottom-row"
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'flex-end',
          gap: '24px',
          flexWrap: 'wrap',
        }}
      >
        <div
          className="invoice-form__words-container"
          style={{ flex: '1 1 380px', maxWidth: '650px', marginBottom: '2px' }}
        >
          <h4 style={{ margin: '0 0 8px 0', fontSize: '13px', fontWeight: 700, color: '#475569' }}>
            Amount in Words
          </h4>
          <div
            className="invoice-form__words-box"
            style={{
              background: '#f8fafc',
              border: '1px solid #e2e8f0',
              borderRadius: '8px',
              padding: '12px 16px',
              fontSize: '13.5px',
              color: '#0f172a',
              fontWeight: 600,
              minHeight: '44px',
              display: 'flex',
              alignItems: 'center',
            }}
          >
            {amountInWords}
          </div>
        </div>

        <div className="invoice-form__summary-card">
          <div className="invoice-form__summary-row">
            <span>Sub Total</span>
            <span>{formatCurrency(calculatedTotals.subTotal)}</span>
          </div>
          <div className="invoice-form__summary-row invoice-form__summary-row--discount">
            <span>Discount</span>
            <span>- {formatCurrency(calculatedTotals.totalDiscount)}</span>
          </div>
          <div className="invoice-form__summary-row">
            <span>Tax</span>
            <span>{formatCurrency(calculatedTotals.totalTax)}</span>
          </div>
          <div className="invoice-form__summary-row invoice-form__summary-row--total">
            <span>Grand Total</span>
            <span>{formatCurrency(calculatedTotals.grandTotal)}</span>
          </div>
        </div>
      </div>

      <div className="invoice-form__payment-card">
        <div className="invoice-form__payment-inputs">
          <div className="invoice-form__payment-input-section">
            <label htmlFor="invoice-paid-amount">Paid Amount (₹)</label>
            <input
              id="invoice-paid-amount"
              type="number"
              min="0"
              max={calculatedTotals.grandTotal}
              step="0.01"
              value={draft.paidAmount}
              onChange={(event) => updateField('paidAmount', event.target.value)}
              onKeyDown={(event) => {
                if (['-', '+', 'e', 'E'].includes(event.key)) event.preventDefault()
              }}
              placeholder="0.00"
              className={errors.paidAmount ? 'is-invalid' : ''}
              disabled={isSubmitting}
            />
            {errors.paidAmount && (
              <span className="invoice-form__payment-error">{errors.paidAmount}</span>
            )}
          </div>

          <div className="invoice-form__payment-input-section">
            <label htmlFor="invoice-payment-method">Payment Method</label>
            <select
              id="invoice-payment-method"
              value={draft.paymentMethod}
              onChange={(e) => updateField('paymentMethod', e.target.value)}
              disabled={isSubmitting}
              className={errors.paymentMethod ? 'is-invalid' : ''}
            >
              <option value="">Select Payment Type</option>
              <option value="Cash">Cash</option>
              <option value="Bank Transfer">Bank Transfer</option>
              <option value="UPI">UPI</option>
              <option value="Card">Card</option>
              <option value="Cheque">Cheque</option>
            </select>
            {errors.paymentMethod && (
              <span className="invoice-form__payment-error">{errors.paymentMethod}</span>
            )}
          </div>
        </div>

        <div className="invoice-form__payment-divider" aria-hidden="true" />

        <div className="invoice-form__payment-metrics">
          <div className="invoice-form__payment-metric">
            <span>Total Amount</span>
            <strong>{formatCurrency(calculatedTotals.grandTotal)}</strong>
          </div>
          <span className="invoice-form__payment-dot" aria-hidden="true">•</span>
          <div className="invoice-form__payment-metric invoice-form__payment-metric--paid">
            <span>Amount Paid</span>
            <strong>{formatCurrency(amountPaid)}</strong>
          </div>
          <span className="invoice-form__payment-dot" aria-hidden="true">•</span>
          <div className="invoice-form__payment-metric invoice-form__payment-metric--balance">
            <span>Balance Due</span>
            <strong>{formatCurrency(balanceDue)}</strong>
          </div>
        </div>
      </div>

      <div className="invoice-form__footer">
        <button
          type="button"
          className="button button-cancel button-secondary"
          onClick={onCancel}
          disabled={isSubmitting}
        >
          Cancel
        </button>
        <button
          type="submit"
          className="button button-primary"
          disabled={isSubmitting}
        >
          Save Invoice
        </button>
      </div>
    </form>
  )
}

export default function CreateInvoiceScreen({ products = [], warehouses = [], customers = [] }) {
  const navigate = useNavigate()
  const [isSaving, setIsSaving] = useState(false)
  const [isLoadingInvoices, setIsLoadingInvoices] = useState(true)
  const [nextInvoiceNo, setNextInvoiceNo] = useState('')
  const [customersList, setCustomersList] = useState(() => (Array.isArray(customers) ? customers : []))

  useEffect(() => {
    let isMounted = true

    async function loadCustomers() {
      try {
        const response = await getCustomers({ page: 1, pageSize: 300 }, { force: true })
        if (isMounted && response?.success && Array.isArray(response.data)) {
          setCustomersList(response.data)
          return
        }
      } catch (err) {
        console.warn('Could not load customers for dropdown:', err)
      }
      if (isMounted && Array.isArray(customers) && customers.length > 0) {
        setCustomersList(customers)
      }
    }

    loadCustomers()

    function handleCustomerDataUpdated() {
      loadCustomers()
    }

    window.addEventListener(CUSTOMER_DATA_UPDATED_EVENT, handleCustomerDataUpdated)

    return () => {
      isMounted = false
      window.removeEventListener(CUSTOMER_DATA_UPDATED_EVENT, handleCustomerDataUpdated)
    }
  }, [customers])

  useEffect(() => {
    async function loadInvoices() {
      try {
        const response = await getInvoices()
        if (response.success) {
          const invoices = response.data || []
          setNextInvoiceNo(generateInvoiceNumber(invoices))
        } else {
          const today = new Date()
          const yyyy = today.getFullYear()
          const mm = String(today.getMonth() + 1).padStart(2, '0')
          const dd = String(today.getDate()).padStart(2, '0')
          setNextInvoiceNo(`INV-${yyyy}${mm}${dd}-001`)
        }
      } catch (err) {
        const today = new Date()
        const yyyy = today.getFullYear()
        const mm = String(today.getMonth() + 1).padStart(2, '0')
        const dd = String(today.getDate()).padStart(2, '0')
        setNextInvoiceNo(`INV-${yyyy}${mm}${dd}-001`)
      } finally {
        setIsLoadingInvoices(false)
      }
    }
    loadInvoices()
  }, [])

  const productOptions = useMemo(
    () =>
      products
        .filter((p) => {
          if (!p || !(p.id ?? p.productId) || !p.name) return false
          if (p.isArchived === true || p.IsArchived === true || p.is_archived === true) return false
          const status = String(p.rawStatus ?? p.sourceStatus ?? p.status ?? '').trim().toLowerCase()
          return status !== 'archived' && status !== 'discontinued'
        })
        .map((product) => ({
          ...product,
          id: String(product.id ?? product.productId),
          name: product.name || `Product ${product.id ?? product.productId}`,
          sku: product.sku || product.SKU || '',
          price: Number(product.price ?? product.Price ?? 0),
          stock: Number(product.stock ?? product.Stock ?? 0),
          unit: product.unit || 'Nos',
          description: product.description || '',
        }))
        .sort((a, b) => a.name.localeCompare(b.name)),
    [products]
  )

  async function handleCreateInvoice(payload) {
    setIsSaving(true)
    try {
      let resolvedCustomerId = payload.customerId || null

      // Automatically save/resolve customer by mobile number (Requirement 6)
      if (!resolvedCustomerId && payload.customerMobile) {
        const cleanMobile = payload.customerMobile.replace(/\D/g, '')
        const normalized10 = cleanMobile.length >= 10 ? cleanMobile.slice(-10) : cleanMobile

        try {
          // Check prop customers or fetch fresh list
          let customerList = Array.isArray(customers) && customers.length > 0 ? customers : []
          if (!customerList.length) {
            const customersRes = await getCustomers({ page: 1, pageSize: 300 })
            if (customersRes?.success && Array.isArray(customersRes?.data)) {
              customerList = customersRes.data
            }
          }

          const existingCustomer = customerList.find((c) => {
            const phoneDigits = String(c.phone || c.mobile || '').replace(/\D/g, '')
            return phoneDigits === cleanMobile || (phoneDigits.length >= 10 && phoneDigits.endsWith(normalized10))
          })

          if (existingCustomer) {
            resolvedCustomerId = Number(existingCustomer.id || existingCustomer.customerId)
            // Update address if missing
            if (payload.billingAddress && !existingCustomer.address) {
              updateCustomer(resolvedCustomerId, {
                ...existingCustomer,
                name: payload.customerName || existingCustomer.name,
                address: payload.billingAddress,
              }).catch(() => {})
            }
          } else {
            // Register new customer automatically in Customers module
            const newCustomerRes = await createCustomer({
              name: payload.customerName || 'Valued Customer',
              phone: cleanMobile,
              address: payload.billingAddress || '',
              status: 'Active',
            })
            if (newCustomerRes?.success && newCustomerRes?.data) {
              resolvedCustomerId = Number(newCustomerRes.data.id || newCustomerRes.data.customerId)
            }
          }
        } catch (customerErr) {
          console.warn('Auto customer registration/lookup warning:', customerErr)
        }
      }

      // Link resolved customer ID. If null, backend auto-creates/links customer from name & mobile snapshot
      const finalPayload = {
        ...payload,
        customerId: resolvedCustomerId || null,
      }

      const response = await createInvoice(finalPayload)
      if (!response.success) {
        showToast({
          type: 'error',
          title: 'Invoices',
          message: response.error || 'Unable to create invoice.',
        })
        return response
      }

      invalidateCustomerCache()

      showToast({
        type: 'success',
        title: 'Invoices',
        message: response.message || 'Invoice created successfully.',
      })
      navigate('/pos/sales')
      return response
    } catch (error) {
      showToast({
        type: 'error',
        title: 'Invoices',
        message: error instanceof Error ? error.message : 'Unable to create invoice.',
      })
    } finally {
      setIsSaving(false)
    }
  }

  if (isLoadingInvoices) {
    return (
      <div className="page sales-page sales-page--create" style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', minHeight: '300px' }}>
        <LoaderCircle className="animate-spin" size={40} style={{ color: '#0284c7' }} />
      </div>
    )
  }

  return (
    <div className="page sales-page sales-page--create">
      <div className="sales-page__breadcrumb-bar" style={{ marginBottom: '16px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
          <h1 style={{ margin: 0, fontSize: '24px', fontWeight: 700, color: '#0f172a' }}>Create Invoice</h1>
        </div>
      </div>

      <div className="card" style={{ padding: '24px', background: '#ffffff', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
        <InvoiceForm
          onSubmit={handleCreateInvoice}
          onCancel={() => navigate('/pos/sales')}
          isSubmitting={isSaving}
          initialInvoiceNo={nextInvoiceNo}
          products={productOptions}
          warehouses={warehouses}
          customers={customersList}
        />
      </div>
    </div>
  )
}
