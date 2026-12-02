using IMSBackend.Models;
using iText.Kernel.Pdf;
using iText.Layout;
using iText.Layout.Element;
using iText.Layout.Properties;
using iText.Kernel.Colors;
using iText.Layout.Borders;

namespace IMSBackend.Services
{
    public class PdfService
    {
        public byte[] GenerateInvoicePdf(
            Invoice invoice)
        {
            using MemoryStream ms = new();

            PdfWriter writer =
                new PdfWriter(ms);

            PdfDocument pdf =
                new PdfDocument(writer);

            Document document =
                new Document(pdf);

            // =========================
            // FROM - BUSINESS DETAILS
            // =========================

            var businessName = !string.IsNullOrWhiteSpace(invoice.BusinessName)
                ? invoice.BusinessName
                : "IMS INVENTORY SYSTEM";

            document.Add(
             new Paragraph(businessName)
              .SetFontSize(20));

            if (!string.IsNullOrWhiteSpace(invoice.BusinessOwnerName))
            {
                document.Add(new Paragraph($"Owner: {invoice.BusinessOwnerName}"));
            }

            if (!string.IsNullOrWhiteSpace(invoice.BusinessAddress))
            {
                document.Add(new Paragraph(invoice.BusinessAddress));
            }

            if (!string.IsNullOrWhiteSpace(invoice.BusinessMobile))
            {
                document.Add(new Paragraph($"Phone: {invoice.BusinessMobile}"));
            }

            if (!string.IsNullOrWhiteSpace(invoice.BusinessEmail))
            {
                document.Add(new Paragraph($"Email: {invoice.BusinessEmail}"));
            }

            if (!string.IsNullOrWhiteSpace(invoice.BusinessGstNumber))
            {
                document.Add(new Paragraph($"GSTIN: {invoice.BusinessGstNumber}"));
            }

            document.Add(new Paragraph(" "));

            document.Add(
                new Paragraph("TAX INVOICE")
                .SetFontSize(16));

            document.Add(new Paragraph(" "));

            // =========================
            // INVOICE & CUSTOMER DETAILS
            // =========================

            document.Add(
                new Paragraph(
                    $"Invoice Number: {invoice.InvoiceNumber}"));

            if (invoice.InvoiceDate.HasValue)
            {
                document.Add(
                    new Paragraph(
                        $"Invoice Date: {invoice.InvoiceDate:dd-MM-yyyy}"));
            }

            var customerName = !string.IsNullOrWhiteSpace(invoice.CustomerName)
                ? invoice.CustomerName
                : (invoice.Customer?.Name ?? "Valued Customer");

            var customerMobile = !string.IsNullOrWhiteSpace(invoice.CustomerMobile)
                ? invoice.CustomerMobile
                : (invoice.Customer?.Phone ?? "");

            var billingAddress = !string.IsNullOrWhiteSpace(invoice.BillingAddress)
                ? invoice.BillingAddress
                : "";

            document.Add(new Paragraph(" "));
            document.Add(new Paragraph("BILL TO:"));
            document.Add(new Paragraph($"Customer Name: {customerName}"));

            if (!string.IsNullOrWhiteSpace(customerMobile))
            {
                document.Add(new Paragraph($"Customer Mobile: {customerMobile}"));
            }

            if (!string.IsNullOrWhiteSpace(billingAddress))
            {
                document.Add(new Paragraph($"Billing Address: {billingAddress}"));
            }

            document.Add(new Paragraph(" "));

            // =========================
            // PRODUCT TABLE
            // =========================

            Table table =
                new Table(4);

            table.SetWidth(
                UnitValue.CreatePercentValue(100));

            // HEADER

            table.AddHeaderCell(
    new Cell().Add(
        new Paragraph("Product")));

            table.AddHeaderCell(
                new Cell().Add(
                    new Paragraph("Qty")));

            table.AddHeaderCell(
                new Cell().Add(
                    new Paragraph("Price")));

            table.AddHeaderCell(
                new Cell().Add(
                    new Paragraph("Total")));

            // DYNAMIC DATA

            foreach (var item in invoice.InvoiceItems!)
            {
                table.AddCell(
                    item.Product?.Name ?? "Product");

                table.AddCell(
                    item.Quantity.ToString());

                table.AddCell(
                    item.Price.ToString());

                table.AddCell(
                    item.Total.ToString());
            }

            document.Add(table);

            document.Add(new Paragraph(" "));

            // =========================
            // TOTALS
            // =========================

            decimal gst =
    invoice.TotalAmount * 0.18m;

            decimal finalAmount =
                invoice.TotalAmount + gst;

            document.Add(
    new Paragraph(
        $"Sub Total: ₹{invoice.TotalAmount:0.00}"));

            document.Add(
                new Paragraph(
                    $"GST (18%): ₹{gst:0.00}"));

            document.Add(
                new Paragraph(
                    $"Grand Total: ₹{finalAmount:0.00}")
                .SetFontSize(16));

            // =========================
            // FOOTER
            // =========================

            document.Add(
                new Paragraph(
                    "Thank you for doing business with IMS."));

            document.Close();

            return ms.ToArray();
        }

        public byte[] GenerateProformaPdf(ProformaInvoice proforma)
        {
            using MemoryStream ms = new();
            using PdfWriter writer = new(ms);
            using PdfDocument pdf = new(writer);
            Document document = new(pdf);

            var businessName = !string.IsNullOrWhiteSpace(proforma.BusinessName)
                ? proforma.BusinessName
                : "IMS INVENTORY SYSTEM";

            document.Add(new Paragraph(businessName).SetFontSize(20));

            if (!string.IsNullOrWhiteSpace(proforma.BusinessOwnerName))
                document.Add(new Paragraph($"Owner: {proforma.BusinessOwnerName}"));

            if (!string.IsNullOrWhiteSpace(proforma.BusinessAddress))
                document.Add(new Paragraph(proforma.BusinessAddress));

            if (!string.IsNullOrWhiteSpace(proforma.BusinessMobile))
                document.Add(new Paragraph($"Phone: {proforma.BusinessMobile}"));

            if (!string.IsNullOrWhiteSpace(proforma.BusinessEmail))
                document.Add(new Paragraph($"Email: {proforma.BusinessEmail}"));

            if (!string.IsNullOrWhiteSpace(proforma.BusinessGstNumber))
                document.Add(new Paragraph($"GSTIN: {proforma.BusinessGstNumber}"));

            document.Add(new Paragraph(" "));
            document.Add(new Paragraph("PROFORMA INVOICE").SetFontSize(18));
            document.Add(new Paragraph($"Date: {proforma.ProformaDate:dd-MM-yyyy}"));
            document.Add(new Paragraph(" "));

            var customerName = !string.IsNullOrWhiteSpace(proforma.CustomerName)
                ? proforma.CustomerName
                : (proforma.Customer?.Name ?? "Valued Customer");
            var customerMobile = !string.IsNullOrWhiteSpace(proforma.CustomerMobile)
                ? proforma.CustomerMobile
                : (proforma.Customer?.Phone ?? "");
            var customerEmail = !string.IsNullOrWhiteSpace(proforma.CustomerEmail)
                ? proforma.CustomerEmail
                : (proforma.Customer?.Email ?? "");
            var billingAddress = !string.IsNullOrWhiteSpace(proforma.BillingAddress)
                ? proforma.BillingAddress
                : "";

            document.Add(new Paragraph("BILL TO:"));
            document.Add(new Paragraph($"Customer Name: {customerName}"));
            if (!string.IsNullOrWhiteSpace(customerMobile))
                document.Add(new Paragraph($"Mobile Number: {customerMobile}"));
            if (!string.IsNullOrWhiteSpace(customerEmail))
                document.Add(new Paragraph($"Email Address: {customerEmail}"));
            if (!string.IsNullOrWhiteSpace(billingAddress))
                document.Add(new Paragraph($"Billing Address: {billingAddress}"));

            document.Add(new Paragraph(" "));

            Table table = new Table(6);
            table.SetWidth(UnitValue.CreatePercentValue(100));

            table.AddHeaderCell(new Cell().Add(new Paragraph("Product")));
            table.AddHeaderCell(new Cell().Add(new Paragraph("Qty")));
            table.AddHeaderCell(new Cell().Add(new Paragraph("Price")));
            table.AddHeaderCell(new Cell().Add(new Paragraph("Discount")));
            table.AddHeaderCell(new Cell().Add(new Paragraph("Tax")));
            table.AddHeaderCell(new Cell().Add(new Paragraph("Total")));

            foreach (var item in proforma.Items ?? Enumerable.Empty<ProformaInvoiceItem>())
            {
                table.AddCell(item.Product?.Name ?? "Product");
                table.AddCell(item.Quantity.ToString("0.##"));
                table.AddCell($"₹{item.Price:0.00}");
                table.AddCell(item.DiscountAmount > 0 ? $"₹{item.DiscountAmount:0.00} ({item.DiscountPercent:0.#}%)" : "-");
                table.AddCell(item.TaxAmount > 0 ? $"₹{item.TaxAmount:0.00} ({item.TaxPercent:0.#}%)" : "-");
                table.AddCell($"₹{item.Total:0.00}");
            }

            document.Add(table);
            document.Add(new Paragraph(" "));

            document.Add(new Paragraph($"Sub Total: ₹{proforma.Subtotal:0.00}"));
            if (proforma.DiscountTotal > 0)
                document.Add(new Paragraph($"Discount: - ₹{proforma.DiscountTotal:0.00}"));
            document.Add(new Paragraph($"Estimated Tax / GST: ₹{proforma.TaxTotal:0.00}"));
            document.Add(new Paragraph($"Grand Total: ₹{proforma.TotalAmount:0.00}").SetFontSize(16));

            if (!string.IsNullOrWhiteSpace(proforma.Notes))
            {
                document.Add(new Paragraph(" "));
                document.Add(new Paragraph($"Notes: {proforma.Notes}"));
            }

            document.Add(new Paragraph(" "));
            document.Add(new Paragraph("THIS IS NOT A TAX INVOICE").SetFontSize(11));
            document.Add(new Paragraph("This document is issued for estimation purposes only."));

            document.Close();

            return ms.ToArray();
        }
    }
}