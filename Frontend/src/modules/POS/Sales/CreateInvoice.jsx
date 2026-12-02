import { useEffect, useMemo, useRef, useState, useCallback } from 'react'
import { createPortal } from 'react-dom'
import { useNavigate, useSearchParams } from 'react-router-dom'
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
  Printer,
  Download,
  FileText,
  ReceiptText,
  Info,
} from 'lucide-react'
import {
  createInvoice,
  createProformaInvoice,
  updateProformaInvoice,
  getProformaInvoiceById,
  getNextInvoiceNumber,
  getBusinessDetails,
  getInvoiceCompanyProfile,
} from '../../../api/businessApi'
import { getCustomers, createCustomer, updateCustomer, CUSTOMER_DATA_UPDATED_EVENT, invalidateCustomerCache } from '../../../api/customersApi'
import { getWarehouses } from '../../../api/warehousesApi'
import { showToast } from '../../../components/common/toast'
import DatePicker from '../../../components/DatePicker'
import { DEFAULT_WAREHOUSES, formatCurrency, getToday } from '../../../utils/helpers'
import { buildInvoiceDocumentModel, validateInvoiceDocumentModel } from './invoiceDocumentModel'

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

function formatFallbackInvoiceNumber(dateString) {
  const cleanDate = (dateString || getToday()).replaceAll('-', '')
  return `INV-${cleanDate}-001`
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

function ProductCombobox({
  products = [],
  value = '',
  onChange,
  disabled = false,
  error = false,
  placeholder = 'Select product',
}) {
  const [isOpen, setIsOpen] = useState(false)
  const [searchTerm, setSearchTerm] = useState('')
  const [isSearching, setIsSearching] = useState(false)
  const [coords, setCoords] = useState(null)
  const [activeIndex, setActiveIndex] = useState(0)
  const containerRef = useRef(null)
  const inputRef = useRef(null)
  const menuRef = useRef(null)

  const selectedProduct = useMemo(
    () => products.find((p) => String(p.id) === String(value)),
    [products, value]
  )

  const filteredProducts = useMemo(() => {
    if (!searchTerm.trim()) return products.slice(0, 50)
    const term = searchTerm.toLowerCase().trim()
    return products
      .filter((p) => {
        const name = String(p.name || '').toLowerCase()
        const sku = String(p.sku || '').toLowerCase()
        return name.includes(term) || sku.includes(term)
      })
      .slice(0, 50)
  }, [products, searchTerm])

  const updatePosition = useCallback(() => {
    if (!containerRef.current) return
    const rect = containerRef.current.getBoundingClientRect()
    const viewportHeight = window.innerHeight
    const spaceBelow = viewportHeight - rect.bottom
    const openAbove = spaceBelow < 220 && rect.top > 220
    const menuHeight = Math.min(240, spaceBelow - 10)

    setCoords({
      left: rect.left,
      width: Math.max(rect.width, 280),
      top: openAbove ? undefined : rect.bottom + 4,
      bottom: openAbove ? viewportHeight - rect.top + 4 : undefined,
      maxHeight: openAbove ? Math.min(240, rect.top - 10) : menuHeight,
    })
  }, [])

  useEffect(() => {
    if (!isOpen) return
    updatePosition()

    function handleClickOutside(event) {
      if (
        containerRef.current &&
        !containerRef.current.contains(event.target) &&
        menuRef.current &&
        !menuRef.current.contains(event.target)
      ) {
        setIsOpen(false)
        setIsSearching(false)
        setSearchTerm('')
      }
    }

    function handleScrollOrResize() {
      updatePosition()
    }

    document.addEventListener('mousedown', handleClickOutside)
    window.addEventListener('scroll', handleScrollOrResize, true)
    window.addEventListener('resize', handleScrollOrResize)

    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
      window.removeEventListener('scroll', handleScrollOrResize, true)
      window.removeEventListener('resize', handleScrollOrResize)
    }
  }, [isOpen, updatePosition])

  useEffect(() => {
    setActiveIndex(0)
  }, [searchTerm, isOpen])

  function handleOpen() {
    if (disabled) return
    updatePosition()
    setIsOpen(true)
    setIsSearching(true)
    setSearchTerm('')
    if (inputRef.current) {
      inputRef.current.select()
    }
  }

  function handleSelect(product) {
    onChange(product.id)
    setIsOpen(false)
    setIsSearching(false)
    setSearchTerm('')
  }

  function handleClear(e) {
    e.preventDefault()
    e.stopPropagation()
    onChange('')
    setSearchTerm('')
    setIsSearching(true)
    setIsOpen(true)
    if (inputRef.current) {
      inputRef.current.focus()
    }
  }

  function handleKeyDown(e) {
    if (!isOpen) {
      if (e.key === 'ArrowDown' || e.key === 'Enter') {
        e.preventDefault()
        handleOpen()
      }
      return
    }

    if (e.key === 'Escape') {
      e.preventDefault()
      setIsOpen(false)
      setIsSearching(false)
      setSearchTerm('')
      return
    }

    if (e.key === 'ArrowDown') {
      e.preventDefault()
      if (filteredProducts.length === 0) return
      setActiveIndex((prev) => (prev + 1) % filteredProducts.length)
      return
    }

    if (e.key === 'ArrowUp') {
      e.preventDefault()
      if (filteredProducts.length === 0) return
      setActiveIndex((prev) => (prev - 1 + filteredProducts.length) % filteredProducts.length)
      return
    }

    if (e.key === 'Enter') {
      e.preventDefault()
      if (filteredProducts.length > 0 && filteredProducts[activeIndex]) {
        handleSelect(filteredProducts[activeIndex])
      }
    }
  }

  const inputValue = isSearching ? searchTerm : (selectedProduct?.name || '')
  const activePlaceholder = isSearching && selectedProduct ? selectedProduct.name : placeholder

  return (
    <div ref={containerRef} style={{ position: 'relative', width: '100%' }}>
      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
        <input
          ref={inputRef}
          type="text"
          placeholder={activePlaceholder}
          value={inputValue}
          onChange={(e) => {
            setIsSearching(true)
            setSearchTerm(e.target.value)
            if (!isOpen) setIsOpen(true)
          }}
          onClick={handleOpen}
          onFocus={handleOpen}
          onKeyDown={handleKeyDown}
          disabled={disabled}
          style={{
            width: '100%',
            paddingRight: value ? '52px' : '28px',
            borderColor: error ? '#ef4444' : undefined,
            fontSize: '13px',
            textOverflow: 'ellipsis',
          }}
        />
        <div
          style={{
            position: 'absolute',
            right: '6px',
            display: 'flex',
            alignItems: 'center',
            gap: '2px',
          }}
        >
          {value && !disabled && (
            <button
              type="button"
              onClick={handleClear}
              style={{
                background: 'none',
                border: 'none',
                padding: '2px',
                cursor: 'pointer',
                color: '#94a3b8',
                display: 'flex',
                alignItems: 'center',
              }}
              title="Clear product"
            >
              <X size={14} />
            </button>
          )}
          <button
            type="button"
            onClick={(e) => {
              e.preventDefault()
              if (isOpen) {
                setIsOpen(false)
                setIsSearching(false)
                setSearchTerm('')
              } else {
                handleOpen()
              }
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
          >
            <ChevronDown
              size={15}
              style={{
                transform: isOpen ? 'rotate(180deg)' : 'none',
                transition: 'transform 0.2s',
              }}
            />
          </button>
        </div>
      </div>

      {isOpen && !disabled && coords && createPortal(
        <div
          ref={menuRef}
          style={{
            position: 'fixed',
            left: coords.left,
            top: coords.top,
            bottom: coords.bottom,
            width: coords.width,
            maxHeight: coords.maxHeight || '240px',
            zIndex: 99999,
            backgroundColor: '#ffffff',
            border: '1px solid #cbd5e1',
            borderRadius: '6px',
            boxShadow: '0 10px 25px -5px rgba(0, 0, 0, 0.15), 0 8px 10px -6px rgba(0, 0, 0, 0.1)',
            overflowY: 'auto',
          }}
        >
          {filteredProducts.length > 0 ? (
            filteredProducts.map((p, idx) => {
              const isSelected = String(p.id) === String(value)
              const isActive = idx === activeIndex
              return (
                <div
                  key={p.id}
                  onClick={() => handleSelect(p)}
                  style={{
                    padding: '8px 12px',
                    cursor: 'pointer',
                    backgroundColor: isActive ? '#f1f5f9' : (isSelected ? '#f0fdf4' : 'transparent'),
                    borderBottom: '1px solid #f1f5f9',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '2px',
                    transition: 'background-color 0.1s ease',
                  }}
                  onMouseEnter={() => setActiveIndex(idx)}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <span style={{ fontSize: '13px', fontWeight: isSelected ? 600 : 500, color: isSelected ? '#166534' : '#0f172a' }}>
                      {p.name}
                    </span>
                    <span style={{ fontSize: '12px', fontWeight: 600, color: '#059669' }}>
                      {formatCurrency(p.price || 0)}
                    </span>
                  </div>
                  <div style={{ display: 'flex', gap: '8px', fontSize: '11px', color: '#64748b' }}>
                    {p.sku ? <span>SKU: {p.sku}</span> : null}
                    {p.stock !== undefined ? <span>• Stock: {p.stock} {p.unit || ''}</span> : null}
                  </div>
                </div>
              )
            })
          ) : (
            <div style={{ padding: '12px', textAlign: 'center', fontSize: '12px', color: '#64748b' }}>
              No products found for "{searchTerm}"
            </div>
          )}
        </div>,
        document.body
      )}
    </div>
  )
}

function toDateInputValue(value) {
  if (!value) return getToday()
  const str = String(value).trim()
  const isoMatch = str.match(/^(\d{4}-\d{2}-\d{2})/)
  if (isoMatch) return isoMatch[1]
  return getToday()
}

function buildInitialDraft(initialInvoiceNo, initialData = null) {
  const baseItems = Array.isArray(initialData?.items) && initialData.items.length > 0
    ? initialData.items.map((item) => ({
        productId: String(item.productId ?? ''),
        description: item.productName || item.description || '',
        hsn: item.hsn || '',
        uom: item.unit || item.uom || 'Nos',
        quantity: String(item.quantity ?? ''),
        unitPrice: String(item.unitPrice ?? item.price ?? '0'),
        discount: String(item.discountPercent ?? item.discount ?? '0'),
        tax: String(item.taxPercent ?? item.tax ?? '18'),
      }))
    : [{ ...defaultItem }]

  return {
    customerId: initialData?.customerId ? Number(initialData.customerId) : null,
    customerName: initialData?.customerName || '',
    customerMobile: (initialData?.customerMobile || initialData?.customerPhone || '').replace(/\D/g, '').slice(0, 10),
    customerEmail: initialData?.customerEmail || '',
    billingAddress: (initialData?.billingAddress || '').slice(0, MAX_BILLING_ADDRESS_LENGTH),
    warehouseId: initialData?.warehouseId ? String(initialData.warehouseId) : 'all',
    invoiceNo: initialInvoiceNo || formatFallbackInvoiceNumber(getToday()),
    invoiceDate: toDateInputValue(initialData?.proformaDate || initialData?.invoiceDate),
    dueDate: '',
    paymentMethod: '',
    notes: initialData?.notes || '',
    paidAmount: '',
    items: baseItems,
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
  initialInvoiceType = 'SALES',
  initialData = null,
  lockInvoiceType = false,
  proformaConversionSource = null,
}) {
  const [invoiceType, setInvoiceType] = useState(initialInvoiceType === 'PROFORMA' ? 'PROFORMA' : 'SALES')
  const [draft, setDraft] = useState(() => buildInitialDraft(initialInvoiceNo, initialData))
  const [selectedRows, setSelectedRows] = useState([])
  const [errors, setErrors] = useState({})
  const [formError, setFormError] = useState('')
  const [warehousesList, setWarehousesList] = useState(propWarehouses)
  const [docAction, setDocAction] = useState('')

  const [businessDetails, setBusinessDetails] = useState({
    businessName: initialData?.businessName || '',
    businessOwnerName: initialData?.businessOwnerName || '',
    businessMobile: initialData?.businessMobile || '',
    businessEmail: initialData?.businessEmail || '',
    businessAddress: initialData?.businessAddress || '',
    gstNumber: initialData?.businessGstNumber || '',
  })
  const [loadingBusiness, setLoadingBusiness] = useState(true)
  const [companyProfile, setCompanyProfile] = useState({})

  useEffect(() => {
    if (initialInvoiceNo) {
      setDraft((prev) => ({ ...prev, invoiceNo: initialInvoiceNo }))
    }
  }, [initialInvoiceNo])

  useEffect(() => {
    let active = true
    getInvoiceCompanyProfile()
      .then((res) => {
        if (active && res?.success && res?.data) {
          setCompanyProfile(res.data)
        }
      })
      .catch(() => {})
    return () => {
      active = false
    }
  }, [])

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
      customerId: toApiId(customer.id ?? customer.customerId, 'Customer'),
      customerName: customer.name || '',
      customerMobile: customerPhone,
      customerEmail: customer.email || '',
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
      customerEmail: '',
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
      customerEmail: '',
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

  function handleInvoiceTypeChange(nextType) {
    if (lockInvoiceType || nextType === invoiceType) return
    setInvoiceType(nextType)
    setErrors((currentValue) => {
      const next = { ...currentValue }
      delete next.invoiceNo
      delete next.paidAmount
      delete next.paymentMethod
      delete next.dueDate
      if (nextType === 'PROFORMA') {
        Object.keys(next).forEach((key) => {
          if (key.endsWith('_quantity') && String(next[key]).includes('available')) {
            delete next[key]
          }
        })
      }
      return next
    })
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

    if (invoiceDate && invoiceType === 'SALES') {
      getNextInvoiceNumber(invoiceDate)
        .then((res) => {
          if (res?.success && res?.data?.invoiceNumber) {
            setDraft((prev) => ({ ...prev, invoiceNo: res.data.invoiceNumber }))
          }
        })
        .catch(() => {})
    }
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

  const allRowsSelected = draft.items.length > 0 && selectedRows.length === draft.items.length

  function toggleSelectAll() {
    if (allRowsSelected) {
      setSelectedRows([])
    } else {
      setSelectedRows(draft.items.map((_, idx) => idx))
    }
  }

  function toggleRowSelect(index) {
    setSelectedRows((prev) =>
      prev.includes(index) ? prev.filter((i) => i !== index) : [...prev, index]
    )
  }

  function handleAddItem() {
    setDraft((currentValue) => ({
      ...currentValue,
      items: [...currentValue.items, { ...defaultItem }],
    }))
    setFormError('')
  }

  function handleDeleteSelected() {
    if (selectedRows.length === 0) {
      showToast({
        type: 'warning',
        title: 'Product / Item Details',
        message: 'Please select at least one item row to delete.',
      })
      return
    }
    const selectedSet = new Set(selectedRows)
    setDraft((currentValue) => {
      const remaining = currentValue.items.filter((_, idx) => !selectedSet.has(idx))
      return {
        ...currentValue,
        items: remaining.length > 0 ? remaining : [{ ...defaultItem }],
      }
    })
    setSelectedRows([])
    setErrors((prev) => {
      const next = { ...prev }
      Object.keys(next).forEach((k) => {
        if (k.startsWith('item_')) delete next[k]
      })
      return next
    })
    setFormError('')
  }

  function handleClearAll() {
    setDraft((currentValue) => ({
      ...currentValue,
      items: [{ ...defaultItem }],
    }))
    setSelectedRows([])
    setErrors((prev) => {
      const next = { ...prev }
      Object.keys(next).forEach((k) => {
        if (k.startsWith('item_')) delete next[k]
      })
      return next
    })
    setFormError('')
  }

  function validate(targetType = invoiceType) {
    const nextErrors = {}
    const isProformaMode = targetType === 'PROFORMA'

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

    if (!isProformaMode && !draft.invoiceNo) {
      nextErrors.invoiceNo = 'Invoice number is required.'
    }

    if (!draft.invoiceDate) {
      nextErrors.invoiceDate = 'Invoice date is required.'
    } else if (draft.invoiceDate > getToday()) {
      nextErrors.invoiceDate = 'Invoice date cannot be in the future.'
    }

    if (!isProformaMode) {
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
    }

    if (draft.items.length === 0 || (draft.items.length === 1 && !draft.items[0].productId)) {
      setErrors(nextErrors)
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

      if (!isProformaMode) {
        const product = productOptions.find((p) => String(p.id) === String(item.productId))
        if (product && Number(product.stock) > 0 && qty > Number(product.stock)) {
          nextErrors[`item_${index}_quantity`] = `Only ${product.stock} unit${Number(product.stock) === 1 ? '' : 's'} available.`
        }
      }
    })

    setErrors(nextErrors)
    const isValid = Object.keys(nextErrors).length === 0
    if (!isValid) {
      setFormError('Please correct the highlighted validation errors.')
    }
    return isValid
  }

  function buildPayload(targetType = invoiceType) {
    const isProformaMode = targetType === 'PROFORMA'
    const mappedItems = calculatedTotals.items.map((item) => {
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
    })

    const selectedCustomer = draft.customerId
      ? customers.find((c) => String(c.id ?? c.customerId) === String(draft.customerId))
      : null

    return {
      invoiceType: isProformaMode ? 'PROFORMA' : 'SALES',
      proformaInvoiceId: !isProformaMode && proformaConversionSource?.proformaId
        ? Number(proformaConversionSource.proformaId)
        : null,
      customerId: draft.customerId ? toApiId(draft.customerId, 'Customer') : null,
      customerName: draft.customerName.trim(),
      customerMobile: draft.customerMobile.trim(),
      customerEmail: draft.customerEmail || selectedCustomer?.email || null,
      billingAddress: draft.billingAddress.trim().slice(0, MAX_BILLING_ADDRESS_LENGTH),
      warehouseId: draft.warehouseId !== 'all' ? toApiId(draft.warehouseId, 'Warehouse') : null,
      invoiceNumber: isProformaMode ? null : (draft.invoiceNo || null),
      invoiceDate: draft.invoiceDate || null,
      proformaDate: isProformaMode ? (draft.invoiceDate || null) : undefined,
      dueDate: isProformaMode ? null : (draft.dueDate || null),
      paidAmount: isProformaMode ? 0 : amountPaid,
      paymentMethod: isProformaMode ? null : (draft.paymentMethod || 'Cash'),
      notes: draft.notes || null,
      businessName: businessDetails.businessName || null,
      businessOwnerName: businessDetails.businessOwnerName || null,
      businessMobile: businessDetails.businessMobile || null,
      businessEmail: businessDetails.businessEmail || null,
      businessAddress: businessDetails.businessAddress || null,
      businessGstNumber: businessDetails.gstNumber || null,
      totalAmount: calculatedTotals.grandTotal,
      items: mappedItems,
    }
  }

  function buildProformaDocumentModel() {
    const payload = buildPayload('PROFORMA')
    const selectedCustomer = draft.customerId
      ? customers.find((c) => String(c.id ?? c.customerId) === String(draft.customerId))
      : null
    const model = buildInvoiceDocumentModel(payload, {
      customer: selectedCustomer || {
        name: payload.customerName,
        phone: payload.customerMobile,
        email: payload.customerEmail,
        billingAddress: payload.billingAddress,
      },
      companyProfile,
    })
    const validationError = validateInvoiceDocumentModel(model)
    if (validationError) {
      throw new Error(validationError)
    }
    return model
  }

  async function handlePrintProforma() {
    setFormError('')
    if (!validate('PROFORMA')) return
    setDocAction('print')
    try {
      const model = buildProformaDocumentModel()
      const { printInvoiceDocument } = await import('./invoicePdf')
      await printInvoiceDocument(model)
    } catch (err) {
      showToast({
        type: 'error',
        title: 'Proforma Invoice',
        message: err instanceof Error ? err.message : 'Unable to print proforma invoice.',
      })
    } finally {
      setDocAction('')
    }
  }

  async function handleDownloadProformaPdf() {
    setFormError('')
    if (!validate('PROFORMA')) return
    setDocAction('pdf')
    try {
      const model = buildProformaDocumentModel()
      const { downloadProfessionalInvoicePdf } = await import('./invoicePdf')
      await downloadProfessionalInvoicePdf(model)
      showToast({
        type: 'success',
        title: 'Proforma Invoice',
        message: 'Proforma invoice PDF downloaded.',
      })
    } catch (err) {
      showToast({
        type: 'error',
        title: 'Proforma Invoice',
        message: err instanceof Error ? err.message : 'Unable to download proforma PDF.',
      })
    } finally {
      setDocAction('')
    }
  }

  async function handleSubmit(event) {
    event.preventDefault()
    if (isSubmitting || docAction) return
    setFormError('')

    if (!validate(invoiceType)) {
      return
    }

    try {
      const payload = buildPayload(invoiceType)
      const response = await onSubmit(payload)

      if (!response?.success) {
        setFormError(response?.error || 'Invoice could not be saved.')
      }
    } catch (error) {
      setFormError(error instanceof Error ? error.message : 'Invoice could not be saved.')
    }
  }

  const isProforma = invoiceType === 'PROFORMA'

  return (
    <form className="invoice-form" onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {formError ? (
        <div className="message-box message-box--error page-error-banner" role="alert">
          <span>{formError}</span>
        </div>
      ) : null}

      {proformaConversionSource ? (
        <div className="invoice-form__conversion-banner" role="status">
          <Info size={16} aria-hidden="true" />
          <span>
            Converting Proforma Invoice ({formatCurrency(proformaConversionSource.totalAmount)}) for{' '}
            <strong>{proformaConversionSource.customerName}</strong> into an official Sales Invoice. Review items, verify stock, and enter payment details before saving.
          </span>
        </div>
      ) : null}

      {/* ============================================================ */}
      {/* 0. INVOICE TYPE SELECTION */}
      {/* ============================================================ */}
      <div className="invoice-form__type-section">
        <div className="invoice-form__type-row">
          <span className="invoice-form__type-label">
            Invoice Type <span className="required-asterisk">*</span>
          </span>
          <div
            className={`invoice-form__type-control${lockInvoiceType ? ' is-locked' : ''}`}
            role="radiogroup"
            aria-label="Invoice Type"
          >
            <label className={`invoice-form__type-option${!isProforma ? ' is-active' : ''}${lockInvoiceType && isProforma ? ' is-disabled' : ''}`}>
              <input
                type="radio"
                name="invoiceType"
                value="SALES"
                checked={!isProforma}
                onChange={() => handleInvoiceTypeChange('SALES')}
                disabled={isSubmitting || (lockInvoiceType && isProforma)}
              />
              <ReceiptText size={15} aria-hidden="true" />
              <span>Sales Invoice</span>
            </label>
            <label className={`invoice-form__type-option${isProforma ? ' is-active' : ''}${lockInvoiceType && !isProforma ? ' is-disabled' : ''}`}>
              <input
                type="radio"
                name="invoiceType"
                value="PROFORMA"
                checked={isProforma}
                onChange={() => handleInvoiceTypeChange('PROFORMA')}
                disabled={isSubmitting || (lockInvoiceType && !isProforma)}
              />
              <FileText size={15} aria-hidden="true" />
              <span>Proforma Invoice</span>
            </label>
          </div>
        </div>

        {isProforma ? (
          <div className="invoice-form__proforma-notice" role="note">
            <Info size={15} aria-hidden="true" />
            <span>
              Proforma invoices are for estimation purposes only and will not affect stock, sales, or financial records.
            </span>
          </div>
        ) : null}
      </div>

      {/* ============================================================ */}
      {/* 1. INVOICE INFORMATION */}
      {/* ============================================================ */}
      <div className="invoice-form__section">
        <div
          className="invoice-form__single-header-grid"
          style={{ gridTemplateColumns: isProforma ? 'repeat(2, minmax(0, 1fr))' : 'repeat(3, minmax(0, 1fr))' }}
        >
          {/* Invoice Number (Shown ONLY for Sales Invoice, Provisional & Read-only) */}
          {!isProforma ? (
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
                title="Provisional invoice number. Final unique number is assigned when the Sales Invoice is saved."
              />
            </label>
          ) : null}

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

      <div className="invoice-form__divider" />

      {/* ============================================================ */}
      {/* 2 & 3. FROM – BUSINESS DETAILS & BILL TO – CUSTOMER DETAILS (Side by Side) */}
      {/* ============================================================ */}
      <div className="invoice-form__parties-row">
        {/* FROM – BUSINESS DETAILS */}
        <div className="invoice-form__party-col">
          <div className="invoice-form__section-header">
            <h3 className="invoice-form__section-title">From – Business Details</h3>
          </div>

          {loadingBusiness ? (
            <div style={{ padding: '16px 0', fontSize: '13px', color: '#64748b', display: 'flex', alignItems: 'center', gap: '8px' }}>
              <LoaderCircle className="animate-spin" size={16} /> Loading business details...
            </div>
          ) : (
            <div className="invoice-form__party-grid">
              <div className="field">
                <span className="invoice-form__field-label">Shop / Business Name</span>
                <div className="invoice-form__readonly-field invoice-form__readonly-field--bold">
                  {businessDetails.businessName || '—'}
                </div>
              </div>

              <div className="field">
                <span className="invoice-form__field-label">Owner Name</span>
                <div className="invoice-form__readonly-field">
                  {businessDetails.businessOwnerName || '—'}
                </div>
              </div>

              <div className="field">
                <span className="invoice-form__field-label">Business Mobile</span>
                <div className="invoice-form__readonly-field">
                  {businessDetails.businessMobile || '—'}
                </div>
              </div>

              <div className="field">
                <span className="invoice-form__field-label">GST Number</span>
                <div className="invoice-form__readonly-field">
                  {businessDetails.gstNumber || 'N/A'}
                </div>
              </div>

              <div className="field" style={{ gridColumn: 'span 2' }}>
                <span className="invoice-form__field-label">Business Email Address</span>
                <div className="invoice-form__readonly-field">
                  {businessDetails.businessEmail || '—'}
                </div>
              </div>

              <div className="field" style={{ gridColumn: 'span 2' }}>
                <span className="invoice-form__field-label">Business Address</span>
                <div className="invoice-form__readonly-field invoice-form__readonly-field--address">
                  {businessDetails.businessAddress || '—'}
                </div>
              </div>
            </div>
          )}
        </div>

        {/* BILL TO – CUSTOMER DETAILS */}
        <div className="invoice-form__party-col">
          <div className="invoice-form__section-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
            <h3 className="invoice-form__section-title">Bill To – Customer Details</h3>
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

          <div className="invoice-form__party-grid">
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
                    borderRadius: '6px',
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
                <span className="invoice-form__field-label">Notes (optional)</span>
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
                    borderRadius: '6px',
                    width: '100%',
                  }}
                />
              </label>
            </div>
          </div>
        </div>
      </div>

      <div className="invoice-form__divider" />

      {/* ============================================================ */}
      {/* 4. PRODUCT / ITEM DETAILS & 5. INVOICE SUMMARY */}
      {/* ============================================================ */}
      <div className="invoice-form__items-wrapper">
        <div className="invoice-form__items-section-header">
          <h3>Product / Item Details</h3>
          <div className="invoice-form__actions-header">
            <button
              type="button"
              className="invoice-form__action-btn-outline invoice-form__action-btn-outline--clear"
              onClick={handleDeleteSelected}
              disabled={isSubmitting}
            >
              <Trash2 size={14} /> Delete Selected
            </button>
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
                <th style={{ width: '44px', textAlign: 'center', borderTopLeftRadius: '9px' }}>
                  <input
                    type="checkbox"
                    checked={allRowsSelected}
                    onChange={toggleSelectAll}
                    disabled={isSubmitting}
                    aria-label="Select all items"
                  />
                </th>
                <th style={{ width: '44px', textAlign: 'center' }}>#</th>
                <th style={{ minWidth: '250px' }}>Item <span className="required-asterisk">*</span></th>
                <th style={{ width: '100px', textAlign: 'center' }}>Qty <span className="required-asterisk">*</span></th>
                <th style={{ width: '160px', textAlign: 'center' }}>Unit Price (₹) <span className="required-asterisk">*</span></th>
                <th style={{ width: '120px', textAlign: 'center' }}>Discount (%)</th>
                <th style={{ width: '105px', textAlign: 'center' }}>Tax (%)</th>
                <th className="invoice-form__th--amount">Amount (₹)</th>
              </tr>
            </thead>
            <tbody>
              {calculatedTotals.items.map((item, index) => (
                <tr key={index}>
                  <td className="invoice-form__cell--center">
                    <input
                      type="checkbox"
                      checked={selectedRows.includes(index)}
                      onChange={() => toggleRowSelect(index)}
                      disabled={isSubmitting}
                      aria-label={`Select row ${index + 1}`}
                    />
                  </td>
                  <td className="invoice-form__cell--center" style={{ color: '#334155', fontWeight: 500 }}>
                    {index + 1}
                  </td>
                  <td>
                    <ProductCombobox
                      products={productOptions}
                      value={item.productId}
                      onChange={(productId) => handleItemProductChange(index, productId)}
                      disabled={isSubmitting}
                      error={Boolean(errors[`item_${index}_productId`])}
                      placeholder="Select product"
                    />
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
                        borderColor: errors[`item_${index}_quantity`] ? '#ef4444' : undefined,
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
                        borderColor: errors[`item_${index}_unitPrice`] ? '#ef4444' : undefined,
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
                  <td className="invoice-form__cell--amount">
                    {formatCurrency(item.rowAmount || 0)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="invoice-form__bottom-row">
          <div className="invoice-form__bottom-left">
            <button
              type="button"
              className="invoice-form__action-btn-outline invoice-form__action-btn-outline--add"
              onClick={handleAddItem}
              disabled={isSubmitting}
            >
              <Plus size={14} /> Add Item
            </button>

            <div className="invoice-form__words-container">
              <span className="invoice-form__words-box">
                {amountInWords}
              </span>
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
      </div>

      {!isProforma ? (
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
      ) : null}

      <div className="invoice-form__footer">
        <button
          type="button"
          className="button button-cancel button-secondary"
          onClick={onCancel}
          disabled={isSubmitting || Boolean(docAction)}
        >
          Cancel
        </button>

        {isProforma ? (
          <>
            <button
              type="button"
              className="button button-secondary"
              onClick={handlePrintProforma}
              disabled={isSubmitting || Boolean(docAction)}
            >
              {docAction === 'print' ? <LoaderCircle size={15} className="animate-spin" /> : <Printer size={15} />}
              Print
            </button>
            <button
              type="button"
              className="button button-secondary"
              onClick={handleDownloadProformaPdf}
              disabled={isSubmitting || Boolean(docAction)}
            >
              {docAction === 'pdf' ? <LoaderCircle size={15} className="animate-spin" /> : <Download size={15} />}
              Download PDF
            </button>
            <button
              type="submit"
              className="button button-primary"
              disabled={isSubmitting || Boolean(docAction)}
            >
              {isSubmitting ? <LoaderCircle size={15} className="animate-spin" /> : null}
              Save Proforma
            </button>
          </>
        ) : (
          <button
            type="submit"
            className="button button-primary"
            disabled={isSubmitting || Boolean(docAction)}
          >
            {isSubmitting ? <LoaderCircle size={15} className="animate-spin" /> : null}
            Save Invoice
          </button>
        )}
      </div>
    </form>
  )
}

export default function CreateInvoiceScreen({ products = [], warehouses = [], customers = [] }) {
  const navigate = useNavigate()
  const [searchParams] = useSearchParams()
  const editProformaId = searchParams.get('proformaId')
  const convertProformaId = searchParams.get('convertProformaId')
  const activeProformaId = editProformaId || convertProformaId
  const isEditProformaMode = Boolean(editProformaId)
  const isConvertMode = Boolean(convertProformaId)

  const [isSaving, setIsSaving] = useState(false)
  const [isLoadingInvoices, setIsLoadingInvoices] = useState(true)
  const [nextInvoiceNo, setNextInvoiceNo] = useState('')
  const [loadedProforma, setLoadedProforma] = useState(null)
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
    let active = true

    async function loadInitialData() {
      setIsLoadingInvoices(true)
      try {
        const previewPromise = getNextInvoiceNumber(getToday())
        const proformaPromise = activeProformaId
          ? getProformaInvoiceById(activeProformaId)
          : Promise.resolve(null)

        const [previewRes, proformaRes] = await Promise.all([previewPromise, proformaPromise])

        if (!active) return

        if (previewRes?.success && previewRes?.data?.invoiceNumber) {
          setNextInvoiceNo(previewRes.data.invoiceNumber)
        } else {
          setNextInvoiceNo(formatFallbackInvoiceNumber(getToday()))
        }

        if (activeProformaId) {
          if (!proformaRes?.success || !proformaRes?.data) {
            showToast({
              type: 'error',
              title: 'Proforma Invoices',
              message: proformaRes?.error || 'Proforma invoice could not be loaded.',
            })
            navigate('/pos/sales?tab=proforma', { replace: true })
            return
          }

          const proforma = proformaRes.data
          if (String(proforma.status || '').toLowerCase() === 'converted' || proforma.convertedInvoiceId) {
            showToast({
              type: 'warning',
              title: 'Proforma Invoices',
              message: 'This proforma invoice has already been converted to a Sales Invoice.',
            })
            navigate('/pos/sales?tab=proforma', { replace: true })
            return
          }

          setLoadedProforma(proforma)
        }
      } catch {
        if (!active) return
        setNextInvoiceNo(formatFallbackInvoiceNumber(getToday()))
        if (activeProformaId) {
          showToast({
            type: 'error',
            title: 'Proforma Invoices',
            message: 'Unable to load proforma invoice.',
          })
          navigate('/pos/sales?tab=proforma', { replace: true })
        }
      } finally {
        if (active) {
          setIsLoadingInvoices(false)
        }
      }
    }

    loadInitialData()
    return () => {
      active = false
    }
  }, [activeProformaId, navigate])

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

  async function handleSubmitInvoice(payload) {
    if (isSaving) return
    setIsSaving(true)
    try {
      if (payload.invoiceType === 'PROFORMA') {
        const response = isEditProformaMode
          ? await updateProformaInvoice(editProformaId, payload)
          : await createProformaInvoice(payload)

        if (!response?.success) {
          showToast({
            type: 'error',
            title: 'Proforma Invoices',
            message: response?.error || 'Unable to save proforma invoice.',
          })
          return response
        }

        showToast({
          type: 'success',
          title: 'Proforma Invoices',
          message: response.message || (isEditProformaMode ? 'Proforma invoice updated successfully.' : 'Proforma invoice saved successfully.'),
        })
        navigate('/pos/sales?tab=proforma')
        return response
      }

      let resolvedCustomerId = payload.customerId ? toApiId(payload.customerId, 'Customer') : null

      // Automatically save/resolve customer by mobile number for official Sales Invoices
      if (!resolvedCustomerId && payload.customerMobile) {
        const cleanMobile = payload.customerMobile.replace(/\D/g, '')
        const normalized10 = cleanMobile.length >= 10 ? cleanMobile.slice(-10) : cleanMobile

        try {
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
            if (payload.billingAddress && !existingCustomer.address) {
              updateCustomer(resolvedCustomerId, {
                ...existingCustomer,
                name: payload.customerName || existingCustomer.name,
                address: payload.billingAddress,
              }).catch(() => {})
            }
          } else {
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
        title: payload?.invoiceType === 'PROFORMA' ? 'Proforma Invoices' : 'Invoices',
        message: error instanceof Error ? error.message : 'Unable to save invoice.',
      })
    } finally {
      setIsSaving(false)
    }
  }

  if (isLoadingInvoices) {
    return (
      <div className="page sales-page sales-page--create" style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', minHeight: '300px' }}>
        <LoaderCircle className="animate-spin" size={40} style={{ color: '#059669' }} />
      </div>
    )
  }

  const pageHeading = isEditProformaMode
    ? 'Edit Proforma Invoice'
    : isConvertMode
      ? 'Convert Proforma to Sales Invoice'
      : 'Create Invoice'

  return (
    <div className="page sales-page sales-page--create">
      <div className="sales-page__breadcrumb-bar" style={{ marginBottom: '6px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h1 style={{ margin: 0, fontSize: '22px', fontWeight: 700, color: '#0f172a' }}>{pageHeading}</h1>
        </div>
      </div>

      <div className="card" style={{ padding: '24px', background: '#ffffff', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
        <InvoiceForm
          key={`${editProformaId || convertProformaId || 'new'}`}
          onSubmit={handleSubmitInvoice}
          onCancel={() => navigate(isEditProformaMode || isConvertMode ? '/pos/sales?tab=proforma' : '/pos/sales')}
          isSubmitting={isSaving}
          initialInvoiceNo={nextInvoiceNo}
          initialInvoiceType={isEditProformaMode ? 'PROFORMA' : 'SALES'}
          initialData={loadedProforma}
          lockInvoiceType={isEditProformaMode || isConvertMode}
          proformaConversionSource={isConvertMode ? loadedProforma : null}
          products={productOptions}
          warehouses={warehouses}
          customers={customersList}
        />
      </div>
    </div>
  )
}
