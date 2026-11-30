using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs.PurchaseReturns
{
    public class CreatePurchaseReturnItemDto
    {
        [Required]
        public int ProductId { get; set; }

        public int? VariantId { get; set; }

        private decimal _quantity;

        [Required]
        [Range(0.001, double.MaxValue,
            ErrorMessage = "Return quantity must be greater than zero.")]
        public decimal Quantity
        {
            get => _quantity;
            set => _quantity = value;
        }

        public decimal Price { get; set; }

        // Both Quantity and ReturnQuantity are supported for JSON binding and controller logic
        public decimal ReturnQuantity
        {
            get => _quantity;
            set => _quantity = value;
        }
    }
}