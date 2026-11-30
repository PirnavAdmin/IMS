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
    }
}