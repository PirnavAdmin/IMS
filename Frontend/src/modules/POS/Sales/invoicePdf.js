import html2canvas from 'html2canvas'
import { jsPDF } from 'jspdf'
import { autoTable } from 'jspdf-autotable'
import React from 'react'
import { createRoot } from 'react-dom/client'
import { flushSync } from 'react-dom'
import InvoiceDocument from './InvoiceDocument'
import { formatInvoiceCurrency, numberToWordsINR } from './invoiceDocumentModel.js'
import { formatDate } from '../../../utils/helpers'

function safeFilename(modelOrValue) {
  const isProforma = typeof modelOrValue === 'object' && modelOrValue?.invoiceType === 'PROFORMA'
  const rawValue = typeof modelOrValue === 'object'
    ? (isProforma
      ? `Proforma-Invoice-${(modelOrValue?.invoiceDate || new Date().toISOString().slice(0, 10)).slice(0, 10)}`
      : modelOrValue?.invoiceNumber)
    : modelOrValue

  const cleanValue = String(rawValue || '')
    .trim()
    .split('')
    .filter((character) => character.charCodeAt(0) >= 32)
    .join('')
    .replace(/[<>:"/\\|?*]/g, '-')
    .replace(/\s+/g, '-')

  if (isProforma) {
    return `${cleanValue || 'Proforma-Invoice'}.pdf`
  }

  const baseName = cleanValue
    ? cleanValue.toLowerCase().startsWith('invoice-')
      ? cleanValue
      : `Invoice-${cleanValue}`
    : 'Invoice'

  return `${baseName}.pdf`
}

function sanitizePdfText(value) {
  if (!value) return ''
  return String(value)
    .replace(/[\u2010-\u2015\u2212]/g, '-')
    .replace(/[\u2018\u2019]/g, "'")
    .replace(/[\u201C\u201D]/g, '"')
    .replace(/[\u2022\u2023\u25E6]/g, '*')
    .replace(/[\u20B9]/g, 'Rs. ')
    .replace(/[^\x00-\x7F]/g, ' ')
    .trim()
}

/**
 * Fallback vector PDF generator in case html2canvas encounters an unsupported environment.
 * Styled to closely replicate the on-screen invoice design.
 */
function createVectorFallbackPdf(model) {
  const isProforma = model?.invoiceType === 'PROFORMA'
  const doc = new jsPDF({
    orientation: 'portrait',
    unit: 'mm',
    format: 'a4',
    compress: true,
  })

  const PAGE_WIDTH = 210
  const PAGE_MARGIN = 12
  const CONTENT_WIDTH = PAGE_WIDTH - (PAGE_MARGIN * 2) // 186mm

  let y = PAGE_MARGIN + 2

  // 1. Header
  doc.setFont('helvetica', 'bold')
  doc.setFontSize(14)
  doc.setTextColor(15, 23, 42)
  doc.text(sanitizePdfText(model.company.name || 'Company Name'), PAGE_MARGIN, y + 4)

  doc.setFontSize(18)
  doc.text(isProforma ? 'PROFORMA INVOICE' : 'INVOICE', PAGE_WIDTH - PAGE_MARGIN, y + 4, { align: 'right' })

  let badgeY = y + 6
  const badgeHeight = 5.5

  if (!isProforma) {
    // Status Badge
    const statusStr = (model.paymentStatus || 'UNPAID').toUpperCase()
    const isPartiallyPaid = statusStr.includes('PARTIAL')
    const isPaid = statusStr.includes('PAID') && !isPartiallyPaid && !statusStr.includes('UNPAID')

    const badgeBg = isPaid ? [240, 253, 244] : isPartiallyPaid ? [255, 247, 237] : [254, 242, 242]
    const badgeBorder = isPaid ? [187, 247, 208] : isPartiallyPaid ? [254, 215, 170] : [254, 202, 202]
    const badgeText = isPaid ? [22, 101, 52] : isPartiallyPaid ? [234, 88, 12] : [220, 38, 38]

    const badgeWidth = Math.max(26, doc.getTextWidth(statusStr) + 8)
    const badgeX = PAGE_WIDTH - PAGE_MARGIN - badgeWidth
    badgeY = y + 10.5

    doc.setFillColor(...badgeBg)
    doc.setDrawColor(...badgeBorder)
    doc.setLineWidth(0.3)
    doc.roundedRect(badgeX, badgeY, badgeWidth, badgeHeight, 2.75, 2.75, 'FD')

    doc.setFont('helvetica', 'bold')
    doc.setFontSize(6.5)
    doc.setTextColor(...badgeText)
    doc.text(statusStr, badgeX + (badgeWidth / 2), badgeY + 3.8, { align: 'center' })
  }

  // Business details under company name
  let compY = y + 8.5
  doc.setFont('helvetica', 'normal')
  doc.setFontSize(7.5)
  doc.setTextColor(71, 85, 105)

  if (model.company.ownerName) {
    doc.text(sanitizePdfText(`Owner: ${model.company.ownerName}`), PAGE_MARGIN, compY)
    compY += 3.6
  }
  if (model.company.phone) {
    doc.text(sanitizePdfText(`Mobile: ${model.company.phone}`), PAGE_MARGIN, compY)
    compY += 3.6
  }
  if (model.company.email) {
    doc.text(sanitizePdfText(`Email: ${model.company.email}`), PAGE_MARGIN, compY)
    compY += 3.6
  }
  if (model.company.address) {
    doc.text(sanitizePdfText(model.company.address), PAGE_MARGIN, compY)
    compY += 3.6
  }
  if (model.company.gstNumber) {
    doc.setFont('helvetica', 'bold')
    doc.text(sanitizePdfText(`GSTIN: ${model.company.gstNumber}`), PAGE_MARGIN, compY)
    compY += 3.6
  }

  y = Math.max(compY, badgeY + badgeHeight + 3)

  // Divider line
  doc.setDrawColor(226, 232, 240)
  doc.setLineWidth(0.3)
  doc.line(PAGE_MARGIN, y, PAGE_WIDTH - PAGE_MARGIN, y)
  y += 4

  // 2. Middle Row: BILL TO and INVOICE DETAILS Cards
  const leftWidth = 100
  const rightWidth = CONTENT_WIDTH - leftWidth - 4
  const cardHeight = 28

  // BILL TO
  doc.setFillColor(248, 250, 252)
  doc.setDrawColor(226, 232, 240)
  doc.setLineWidth(0.25)
  doc.roundedRect(PAGE_MARGIN, y, leftWidth, cardHeight, 1.5, 1.5, 'FD')

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(7)
  doc.setTextColor(5, 150, 105) // brand green
  doc.text('BILL TO', PAGE_MARGIN + 3.5, y + 4.5)

  doc.line(PAGE_MARGIN + 3.5, y + 6, PAGE_MARGIN + leftWidth - 3.5, y + 6)

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(9)
  doc.setTextColor(15, 23, 42)
  doc.text(sanitizePdfText(model.customer?.name || model.customer?.companyName || 'Valued Customer'), PAGE_MARGIN + 3.5, y + 10.5)

  let cY = y + 14.5
  doc.setFont('helvetica', 'normal')
  doc.setFontSize(7.5)
  doc.setTextColor(71, 85, 105)
  if (model.customer?.phone) {
    doc.text(`Mobile: ${sanitizePdfText(model.customer.phone)}`, PAGE_MARGIN + 3.5, cY)
    cY += 3.6
  }
  if (model.customer?.email) {
    doc.text(`Email: ${sanitizePdfText(model.customer.email)}`, PAGE_MARGIN + 3.5, cY)
    cY += 3.6
  }
  if (model.customer?.billingAddress) {
    doc.text(sanitizePdfText(model.customer.billingAddress), PAGE_MARGIN + 3.5, cY)
  }

  // INVOICE / PROFORMA DETAILS
  const rightX = PAGE_MARGIN + leftWidth + 4
  doc.setFillColor(248, 250, 252)
  doc.roundedRect(rightX, y, rightWidth, cardHeight, 1.5, 1.5, 'FD')

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(7)
  doc.setTextColor(5, 150, 105)
  doc.text(isProforma ? 'PROFORMA DETAILS' : 'INVOICE DETAILS', rightX + 3.5, y + 4.5)

  doc.line(rightX + 3.5, y + 6, rightX + rightWidth - 3.5, y + 6)

  let rY = y + 11
  if (!isProforma && model.invoiceNumber) {
    doc.setFont('helvetica', 'normal')
    doc.setFontSize(7.5)
    doc.setTextColor(100, 116, 139)
    doc.text('Invoice Number', rightX + 3.5, rY)
    doc.setFont('helvetica', 'bold')
    doc.setTextColor(15, 23, 42)
    doc.text(sanitizePdfText(model.invoiceNumber || '-'), rightX + rightWidth - 3.5, rY, { align: 'right' })
    rY += 5
  }

  doc.setFont('helvetica', 'normal')
  doc.setFontSize(7.5)
  doc.setTextColor(100, 116, 139)
  doc.text('Invoice Date', rightX + 3.5, rY)
  doc.setFont('helvetica', 'bold')
  doc.setTextColor(15, 23, 42)
  doc.text(formatDate(model.invoiceDate) || '-', rightX + rightWidth - 3.5, rY, { align: 'right' })

  y += cardHeight + 4

  // 3. Product Table
  autoTable(doc, {
    startY: y,
    margin: { left: PAGE_MARGIN, right: PAGE_MARGIN },
    tableWidth: CONTENT_WIDTH,
    showHead: 'everyPage',
    theme: 'grid',
    head: [[
      'S.NO.',
      'PRODUCT NAME',
      'SKU',
      'QUANTITY',
      'UNIT',
      'UNIT PRICE',
      'DISCOUNT',
      'TAX / GST',
      'TOTAL',
    ]],
    body: model.items.map((item, idx) => [
      String(idx + 1),
      sanitizePdfText(item.productName || '-'),
      sanitizePdfText(item.sku || '-'),
      item.quantity.toLocaleString('en-IN'),
      sanitizePdfText(item.unit || '-'),
      formatInvoiceCurrency(item.unitPrice),
      item.discountAmount > 0 ? `${formatInvoiceCurrency(item.discountAmount)}\n(${item.discountPercent}%)` : '-',
      item.taxAmount > 0 ? `${formatInvoiceCurrency(item.taxAmount)}\n(${item.taxPercent}%)` : '-',
      formatInvoiceCurrency(item.total),
    ]),
    styles: {
      font: 'helvetica',
      fontSize: 7.2,
      cellPadding: 2.2,
      lineColor: [226, 232, 240],
      lineWidth: 0.2,
      textColor: [51, 65, 85],
      valign: 'middle',
    },
    headStyles: {
      fillColor: [241, 245, 249],
      textColor: [15, 23, 42],
      fontStyle: 'bold',
      fontSize: 6.8,
      lineColor: [226, 232, 240],
      lineWidth: 0.2,
      cellPadding: 2.8,
    },
    columnStyles: {
      0: { cellWidth: 10, halign: 'center' },
      1: { cellWidth: 56, fontStyle: 'bold', textColor: [15, 23, 42] },
      2: { cellWidth: 20 },
      3: { cellWidth: 14, halign: 'center', fontStyle: 'bold', textColor: [15, 23, 42] },
      4: { cellWidth: 12, halign: 'center' },
      5: { cellWidth: 20, halign: 'right' },
      6: { cellWidth: 16, halign: 'right' },
      7: { cellWidth: 18, halign: 'right' },
      8: { cellWidth: 20, halign: 'right', fontStyle: 'bold', textColor: [15, 23, 42] },
    },
  })

  y = doc.lastAutoTable.finalY + 4

  // 4. Closing Area: AMOUNT IN WORDS (Left) & Summary (Right)
  const hasPaidAny = !isProforma && Number(model.summary.paidAmount) > 0
  const hasBalance = !isProforma && Number(model.summary.balanceAmount) > 0
  const isBalanceWords = hasPaidAny && hasBalance

  const wordsLabel = isBalanceWords ? 'REMAINING BALANCE IN WORDS' : 'AMOUNT IN WORDS'
  const wordsAmount = isBalanceWords ? model.summary.balanceAmount : model.summary.grandTotal
  const wordsText = numberToWordsINR(wordsAmount)

  const wordsY = y + 17
  doc.setFillColor(248, 250, 252)
  doc.setDrawColor(226, 232, 240)
  doc.setLineWidth(0.25)
  doc.roundedRect(PAGE_MARGIN, wordsY, leftWidth, 14, 1.5, 1.5, 'FD')

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(6)
  doc.setTextColor(100, 116, 139)
  doc.text(wordsLabel, PAGE_MARGIN + 3.5, wordsY + 4.5)

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(7.5)
  doc.setTextColor(15, 23, 42)
  doc.text(sanitizePdfText(wordsText), PAGE_MARGIN + 3.5, wordsY + 9.5)

  // Summary Table (Right)
  const sumY = y
  const sumRows = [
    ['Subtotal', formatInvoiceCurrency(model.summary.subtotal)],
    model.summary.discount > 0 ? ['Discount', `- ${formatInvoiceCurrency(model.summary.discount)}`] : null,
    [isProforma ? 'Estimated Tax / GST' : 'Tax / GST', formatInvoiceCurrency(model.summary.tax)],
  ].filter(Boolean)

  let sY = sumY + 4
  sumRows.forEach(([lbl, val]) => {
    doc.setFont('helvetica', 'normal')
    doc.setFontSize(7.5)
    doc.setTextColor(100, 116, 139)
    doc.text(lbl, rightX + 3.5, sY)
    doc.setFont('helvetica', 'bold')
    doc.setTextColor(15, 23, 42)
    doc.text(val, rightX + rightWidth - 3.5, sY, { align: 'right' })
    sY += 5
  })

  // Grand Total Banner (Soft green)
  doc.setFillColor(236, 253, 245)
  doc.setDrawColor(5, 150, 105)
  doc.setLineWidth(0.3)
  doc.roundedRect(rightX, sY, rightWidth, 7.5, 1, 1, 'FD')

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(8)
  doc.setTextColor(4, 120, 87)
  doc.text('Grand Total', rightX + 3.5, sY + 5)
  doc.text(formatInvoiceCurrency(model.summary.grandTotal), rightX + rightWidth - 3.5, sY + 5, { align: 'right' })
  sY += 10.5

  if (!isProforma) {
    // Amount Paid & Balance Due
    doc.setFont('helvetica', 'normal')
    doc.setFontSize(7.5)
    doc.setTextColor(100, 116, 139)
    doc.text('Amount Paid', rightX + 3.5, sY)
    doc.setFont('helvetica', 'bold')
    doc.setTextColor(15, 23, 42)
    doc.text(formatInvoiceCurrency(model.summary.paidAmount), rightX + rightWidth - 3.5, sY, { align: 'right' })

    sY += 5
    doc.setFont('helvetica', 'bold')
    doc.setFontSize(8)
    doc.setTextColor(15, 23, 42)
    doc.text('Balance Due', rightX + 3.5, sY)

    const isDue = model.summary.balanceAmount > 0
    doc.setTextColor(...(isDue ? [220, 38, 38] : [22, 101, 52]))
    doc.text(formatInvoiceCurrency(model.summary.balanceAmount), rightX + rightWidth - 3.5, sY, { align: 'right' })
  }

  // 5. Signature Section
  sY += 10
  const sigX = rightX + rightWidth - 50
  doc.setDrawColor(148, 163, 184)
  doc.setLineWidth(0.3)
  doc.line(sigX, sY, rightX + rightWidth, sY)

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(7.5)
  doc.setTextColor(15, 23, 42)
  doc.text(model.authorizedBy || 'Authorized Signatory', rightX + rightWidth, sY + 4, { align: 'right' })

  if (model.company.name) {
    doc.setFont('helvetica', 'normal')
    doc.setFontSize(6.5)
    doc.setTextColor(100, 116, 139)
    doc.text(sanitizePdfText(`For ${model.company.name}`), rightX + rightWidth, sY + 7.5, { align: 'right' })
  }

  if (isProforma) {
    const discY = Math.max(sY + 14, wordsY + 20)
    doc.setFillColor(248, 250, 252)
    doc.setDrawColor(203, 213, 225)
    doc.setLineWidth(0.25)
    doc.roundedRect(PAGE_MARGIN, discY, CONTENT_WIDTH, 13, 1.5, 1.5, 'FD')

    doc.setFont('helvetica', 'bold')
    doc.setFontSize(8)
    doc.setTextColor(15, 23, 42)
    doc.text('THIS IS NOT A TAX INVOICE', PAGE_WIDTH / 2, discY + 5, { align: 'center' })

    doc.setFont('helvetica', 'normal')
    doc.setFontSize(7.2)
    doc.setTextColor(100, 116, 139)
    doc.text('This document is issued for estimation purposes only.', PAGE_WIDTH / 2, discY + 9.8, { align: 'center' })
  }

  return doc
}

export async function createProfessionalInvoicePdf(model) {
  let tempContainer = null
  let root = null

  try {
    tempContainer = document.createElement('div')
    tempContainer.id = 'temp-pdf-render-container'
    tempContainer.style.position = 'fixed'
    tempContainer.style.top = '0'
    tempContainer.style.left = '0'
    tempContainer.style.width = '794px' // Standard A4 width at 96 DPI
    tempContainer.style.backgroundColor = '#ffffff'
    tempContainer.style.zIndex = '-9999'
    tempContainer.style.opacity = '1'
    tempContainer.style.pointerEvents = 'none'
    document.body.appendChild(tempContainer)

    root = createRoot(tempContainer)
    flushSync(() => {
      root.render(React.createElement(InvoiceDocument, { model }))
    })

    const elementToCapture = tempContainer.querySelector('.invoice-document')

    if (elementToCapture) {
      // Ensure all fonts are ready
      if (document.fonts?.ready) {
        await document.fonts.ready
      }

      // Ensure all images are loaded
      const images = [...elementToCapture.querySelectorAll('img')]
      await Promise.all(
        images.map((img) =>
          img.complete
            ? Promise.resolve()
            : new Promise((res) => {
                const timeout = setTimeout(res, 1500)
                img.onload = () => { clearTimeout(timeout); res() }
                img.onerror = () => { clearTimeout(timeout); res() }
              })
        )
      )

      await new Promise((resolve) => window.requestAnimationFrame(() => window.requestAnimationFrame(resolve)))

      const canvas = await html2canvas(elementToCapture, {
        scale: 2.5,
        useCORS: true,
        backgroundColor: '#ffffff',
        logging: false,
        windowWidth: 1200,
        scrollX: 0,
        scrollY: 0,
      })

      const pdf = new jsPDF({
        orientation: 'portrait',
        unit: 'mm',
        format: 'a4',
        compress: true,
      })

      const pdfWidth = 210
      const pdfHeight = 297
      const margin = 10
      const contentWidth = pdfWidth - (margin * 2) // 190mm
      const contentHeight = (canvas.height * contentWidth) / canvas.width

      const imgData = canvas.toDataURL('image/png')

      if (contentHeight <= pdfHeight - (margin * 2)) {
        pdf.addImage(imgData, 'PNG', margin, margin, contentWidth, contentHeight, undefined, 'FAST')
      } else {
        let remainingHeight = contentHeight
        let position = margin

        while (remainingHeight > 0) {
          pdf.addImage(imgData, 'PNG', margin, position, contentWidth, contentHeight, undefined, 'FAST')
          remainingHeight -= (pdfHeight - (margin * 2))
          position -= (pdfHeight - (margin * 2))
          if (remainingHeight > 0) {
            pdf.addPage()
          }
        }
      }

      return pdf
    }
  } catch (canvasErr) {
    console.warn('html2canvas failed, falling back to precision vector PDF:', canvasErr)
  } finally {
    if (tempContainer) {
      if (root) {
        try { root.unmount() } catch {}
      }
      try { tempContainer.remove() } catch {}
    }
  }

  // Fallback to precision vector PDF matching the image
  return createVectorFallbackPdf(model)
}

export async function downloadProfessionalInvoicePdf(model) {
  const pdf = await createProfessionalInvoicePdf(model)
  pdf.save(safeFilename(model))
}
function getInvoicePrintStyles() {
  return `
    @page {
      size: A4 portrait;
      margin: 0; /* Suppresses default browser header (title/date) and footer (URL/pages) */
    }
    * {
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
      color-adjust: exact !important;
      box-sizing: border-box;
    }
    html, body {
      margin: 0 !important;
      padding: 0 !important;
      background: #ffffff !important;
      width: 100% !important;
      box-sizing: border-box !important;
      color: #0f172a !important;
      font-family: Inter, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
    }
    #print-root {
      width: 100% !important;
      margin: 0 auto !important;
      padding: 0 !important;
      box-sizing: border-box !important;
    }
    .invoice-document {
      display: block !important;
      position: static !important;
      width: 100% !important;
      max-width: 186mm !important;
      margin: 0 auto !important;
      padding: 12mm 0 !important;
      background: #ffffff !important;
      border: none !important;
      border-radius: 0 !important;
      box-shadow: none !important;
      box-sizing: border-box !important;
    }
    .invoice-document__header {
      display: flex !important;
      flex-direction: row !important;
      justify-content: space-between !important;
      align-items: flex-start !important;
      gap: 20px !important;
      border-bottom: 2px solid #e2e8f0 !important;
      padding-bottom: 14px !important;
      margin-bottom: 14px !important;
      width: 100% !important;
    }
    .invoice-document__brand {
      flex: 1 1 auto !important;
      min-width: 0 !important;
    }
    .invoice-document__title-block {
      text-align: right !important;
      display: block !important;
      margin-left: auto !important;
      flex-shrink: 0 !important;
    }
    .invoice-document__title {
      display: block !important;
      color: #0f172a !important;
      font-size: 22px !important;
      font-weight: 800 !important;
      letter-spacing: 0.06em !important;
      line-height: 1.2 !important;
      margin: 0 0 8px 0 !important;
      padding: 0 !important;
      text-transform: uppercase !important;
      text-align: right !important;
    }
    .invoice-document__status-wrap {
      display: block !important;
      margin: 0 !important;
      padding: 0 !important;
      text-align: right !important;
    }
    .invoice-document__status {
      display: inline-block !important;
      padding: 3px 12px 3.5px 12px !important;
      line-height: 1 !important;
      border-radius: 9999px !important;
      font-size: 9.5px !important;
      font-weight: 750 !important;
      letter-spacing: 0.05em !important;
      text-transform: uppercase !important;
      white-space: nowrap !important;
      text-align: center !important;
      box-sizing: border-box !important;
      vertical-align: middle !important;
    }
    .invoice-document__status--paid {
      border-color: #bbf7d0 !important;
      background-color: #f0fdf4 !important;
      color: #16a34a !important;
    }
    .invoice-document__status--partially-paid {
      border-color: #fed7aa !important;
      background-color: #fff7ed !important;
      color: #ea580c !important;
    }
    .invoice-document__status--unpaid {
      border-color: #fecaca !important;
      background-color: #fef2f2 !important;
      color: #dc2626 !important;
    }
    .invoice-document__meta-row {
      display: grid !important;
      grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr) !important;
      gap: 16px !important;
      margin-bottom: 14px !important;
    }
    .invoice-document__bill-to-card,
    .invoice-document__info-card {
      background: #f8fafc !important;
      border: 1px solid #e2e8f0 !important;
      border-radius: 6px !important;
      padding: 10px 14px !important;
    }
    .invoice-document__section-heading {
      color: #059669 !important;
      font-size: 10px !important;
      font-weight: 800 !important;
      letter-spacing: 0.06em !important;
      margin-bottom: 6px !important;
      text-transform: uppercase !important;
    }
    .invoice-document__customer-name {
      color: #0f172a !important;
      font-size: 13px !important;
      font-weight: 700 !important;
      line-height: 1.3 !important;
      margin-bottom: 3px !important;
    }
    .invoice-document__customer-line {
      color: #475569 !important;
      font-size: 10px !important;
      line-height: 1.4 !important;
      margin-bottom: 1px !important;
    }
    .invoice-document__detail-grid {
      display: flex !important;
      flex-direction: column !important;
      gap: 4px !important;
    }
    .invoice-document__detail-row {
      display: flex !important;
      justify-content: space-between !important;
      align-items: center !important;
      font-size: 10.5px !important;
      line-height: 1.35 !important;
    }
    .invoice-document__detail-label {
      color: #64748b !important;
      font-weight: 500 !important;
    }
    .invoice-document__detail-value {
      color: #0f172a !important;
      font-weight: 700 !important;
    }
    .invoice-document__table-wrap {
      border: 1px solid #e2e8f0 !important;
      border-radius: 6px !important;
      overflow: hidden !important;
      margin-bottom: 14px !important;
    }
    .invoice-document__items {
      width: 100% !important;
      border-collapse: collapse !important;
      table-layout: fixed !important;
      font-size: 10.5px !important;
    }
    .invoice-document__items thead {
      display: table-header-group !important;
    }
    .invoice-document__items tr,
    .invoice-document__items td,
    .invoice-document__items th {
      break-inside: avoid !important;
      page-break-inside: avoid !important;
    }
    .invoice-document__items th {
      background: #f1f5f9 !important;
      color: #0f172a !important;
      font-size: 9px !important;
      font-weight: 750 !important;
      letter-spacing: 0.04em !important;
      text-transform: uppercase !important;
      padding: 7px 8px !important;
      border-bottom: 1.5px solid #e2e8f0 !important;
      white-space: nowrap !important;
    }
    .invoice-document__items td {
      padding: 7px 8px !important;
      border-bottom: 1px solid #e2e8f0 !important;
      color: #334155 !important;
      vertical-align: middle !important;
    }
    .invoice-document__center {
      text-align: center !important;
    }
    .invoice-document__numeric {
      text-align: right !important;
      font-variant-numeric: tabular-nums !important;
    }
    .invoice-document__product-name {
      color: #0f172a !important;
      font-weight: 600 !important;
      overflow-wrap: break-word !important;
    }
    .invoice-document__cell-qty {
      font-weight: 700 !important;
      color: #0f172a !important;
    }
    .invoice-document__line-total {
      font-weight: 700 !important;
      color: #0f172a !important;
    }
    .invoice-document__col-serial { width: 5% !important; }
    .invoice-document__col-product { width: 28% !important; }
    .invoice-document__col-sku { width: 13% !important; }
    .invoice-document__col-quantity { width: 10% !important; }
    .invoice-document__col-unit { width: 6% !important; }
    .invoice-document__col-price { width: 11% !important; }
    .invoice-document__col-discount { width: 8% !important; }
    .invoice-document__col-tax { width: 8% !important; }
    .invoice-document__col-total { width: 11% !important; }
    .invoice-document__closing {
      display: grid !important;
      grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr) !important;
      gap: 16px !important;
      align-items: start !important;
    }
    .invoice-document__closing-left {
      display: flex !important;
      flex-direction: column !important;
      justify-content: flex-start !important;
      gap: 12px !important;
    }
    .invoice-document__closing-right {
      display: flex !important;
      flex-direction: column !important;
    }
    .invoice-document__terms-card {
      padding: 8px 12px !important;
      border: 1px solid #e2e8f0 !important;
      border-radius: 6px !important;
      background: #f8fafc !important;
      font-size: 9.5px !important;
    }
    .invoice-document__terms-label {
      display: block !important;
      color: #047857 !important;
      font-weight: 750 !important;
      font-size: 8.5px !important;
      text-transform: uppercase !important;
      margin-bottom: 2px !important;
    }
    .invoice-document__amount-words-card {
      padding: 8px 12px !important;
      border: 1px solid #e2e8f0 !important;
      border-radius: 6px !important;
      background: #f8fafc !important;
      margin-top: 102px !important;
    }
    .invoice-document__amount-words-card--total-align {
      margin-top: 102px !important;
    }
    .invoice-document__terms-card + .invoice-document__amount-words-card--total-align {
      margin-top: 10px !important;
    }
    .invoice-document__amount-words-card--balance-align {
      margin-top: 102px !important;
    }
    .invoice-document__terms-card + .invoice-document__amount-words-card--balance-align {
      margin-top: 10px !important;
    }
    .invoice-document__amount-words-label {
      display: block !important;
      color: #64748b !important;
      font-size: 8.5px !important;
      font-weight: 750 !important;
      letter-spacing: 0.05em !important;
      margin-bottom: 2px !important;
      text-transform: uppercase !important;
    }
    .invoice-document__amount-words-text {
      color: #0f172a !important;
      font-size: 10.5px !important;
      font-weight: 700 !important;
      line-height: 1.35 !important;
      margin: 0 !important;
    }
    .invoice-document__summary {
      display: flex !important;
      flex-direction: column !important;
      border: 1px solid #e2e8f0 !important;
      border-radius: 6px !important;
      overflow: hidden !important;
      background: #ffffff !important;
      margin-bottom: 12px !important;
    }
    .invoice-document__summary-row {
      display: flex !important;
      justify-content: space-between !important;
      align-items: center !important;
      padding: 5px 12px !important;
      font-size: 11px !important;
      border-bottom: 1px solid #f1f5f9 !important;
      color: #64748b !important;
    }
    .invoice-document__summary-value {
      font-weight: 700 !important;
      color: #0f172a !important;
      font-variant-numeric: tabular-nums !important;
    }
    .invoice-document__summary-row--grand-total {
      background: #ecfdf5 !important;
      border-top: 1.5px solid #059669 !important;
      border-bottom: 1.5px solid #059669 !important;
      color: #047857 !important;
      font-weight: 800 !important;
      padding: 7px 12px !important;
      font-size: 12px !important;
    }
    .invoice-document__grand-total-amount {
      color: #047857 !important;
      font-size: 13px !important;
    }
    .invoice-document__summary-row--balance {
      font-size: 12px !important;
      padding: 6px 12px !important;
      background: #f8fafc !important;
    }
    .invoice-document__balance--due {
      color: #dc2626 !important;
      font-weight: 800 !important;
    }
    .invoice-document__balance--cleared {
      color: #16a34a !important;
      font-weight: 800 !important;
    }
    .invoice-document__signature {
      display: flex !important;
      flex-direction: column !important;
      align-items: flex-end !important;
      margin-top: 10px !important;
      text-align: right !important;
      break-inside: avoid !important;
    }
    .invoice-document__signature-space {
      height: 28px !important;
    }
    .invoice-document__signature-line {
      width: 140px !important;
      height: 1px !important;
      background: #94a3b8 !important;
      margin-bottom: 4px !important;
    }
    .invoice-document__signature-name {
      color: #0f172a !important;
      font-size: 10.5px !important;
      font-weight: 700 !important;
    }
    .invoice-document__signature-for {
      color: #64748b !important;
      font-size: 9px !important;
      margin-top: 1px !important;
    }
    .invoice-document__disclaimer {
      margin-top: 8px !important;
      padding: 10px 14px !important;
      border: 1px solid #cbd5e1 !important;
      border-left: 3px solid #059669 !important;
      border-radius: 6px !important;
      background: #f8fafc !important;
      text-align: center !important;
      break-inside: avoid !important;
    }
    .invoice-document__disclaimer-title {
      display: block !important;
      color: #0f172a !important;
      font-size: 10.5px !important;
      font-weight: 800 !important;
      letter-spacing: 0.06em !important;
      text-transform: uppercase !important;
      margin-bottom: 2px !important;
    }
    .invoice-document__disclaimer-text {
      color: #64748b !important;
      font-size: 9.5px !important;
      margin: 0 !important;
    }
  `;
}

/**
 * Isolated in-page iframe printing to guarantee the exact visual invoice layout
 * matches the on-screen design, without opening separate browser windows or interfering
 * with application modals and headers.
 */
export async function printInvoiceDocument(model) {
  return new Promise((resolve, reject) => {
    try {
      let iframe = document.getElementById('invoice-print-frame')
      if (iframe) {
        try {
          iframe.remove()
        } catch {}
      }

      iframe = document.createElement('iframe')
      iframe.id = 'invoice-print-frame'
      iframe.setAttribute(
        'style',
        'position: fixed; left: -10000px; top: 0; width: 210mm; height: 297mm; border: none; opacity: 0; pointer-events: none; z-index: -99999;'
      )
      document.body.appendChild(iframe)

      const iframeDoc = iframe.contentWindow?.document
      if (!iframeDoc) {
        throw new Error('Failed to access print iframe document.')
      }

      iframeDoc.open()
      iframeDoc.write(`<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>${model.invoiceType === 'PROFORMA' ? 'Proforma Invoice' : `Invoice - ${model.invoiceNumber || 'Print'}`}</title>
</head>
<body style="margin: 0; padding: 0; background: #ffffff;">
  <div id="print-root"></div>
</body>
</html>`)
      iframeDoc.close()

      const styles = document.querySelectorAll('link[rel="stylesheet"], style')
      styles.forEach((styleNode) => {
        try {
          iframeDoc.head.appendChild(styleNode.cloneNode(true))
        } catch {}
      })

      const printStyleTag = iframeDoc.createElement('style')
      printStyleTag.textContent = getInvoicePrintStyles()
      iframeDoc.head.appendChild(printStyleTag)

      const mountNode = iframeDoc.getElementById('print-root')
      const root = createRoot(mountNode)
      flushSync(() => {
        root.render(React.createElement(InvoiceDocument, { model, printRoot: true }))
      })

      const doPrint = () => {
        setTimeout(() => {
          try {
            iframe.contentWindow.focus()
            iframe.contentWindow.print()
          } catch (printErr) {
            console.error('Iframe print error:', printErr)
          } finally {
            setTimeout(() => {
              try {
                root.unmount()
                iframe.remove()
              } catch {}
            }, 1000)
            resolve()
          }
        }, 250)
      }

      if (iframeDoc.fonts?.ready) {
        iframeDoc.fonts.ready.then(doPrint).catch(doPrint)
      } else {
        doPrint()
      }
    } catch (err) {
      reject(err)
    }
  })
}
