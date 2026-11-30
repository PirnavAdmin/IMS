using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    public class BusinessDetailsDto
    {
        private string? _businessName;
        [Required(ErrorMessage = "Business / Shop Name is required.")]
        [StringLength(255)]
        public string? BusinessName
        {
            get => !string.IsNullOrWhiteSpace(_businessName) ? _businessName : CompanyName;
            set => _businessName = value;
        }

        public string? CompanyName { get; set; }

        [Required(ErrorMessage = "Business Owner Name is required.")]
        [StringLength(255)]
        public string? BusinessOwnerName { get; set; }

        private string? _businessMobile;
        [Required(ErrorMessage = "Business Mobile Number is required.")]
        [StringLength(50)]
        public string? BusinessMobile
        {
            get => !string.IsNullOrWhiteSpace(_businessMobile) ? _businessMobile : CompanyPhone;
            set => _businessMobile = value;
        }

        public string? CompanyPhone { get; set; }

        private string? _businessEmail;
        [Required(ErrorMessage = "Business Email Address is required.")]
        [EmailAddress(ErrorMessage = "Invalid business email address format.")]
        [StringLength(255)]
        public string? BusinessEmail
        {
            get => !string.IsNullOrWhiteSpace(_businessEmail) ? _businessEmail : CompanyEmail;
            set => _businessEmail = value;
        }

        public string? CompanyEmail { get; set; }

        private string? _businessAddress;
        [Required(ErrorMessage = "Business Address is required.")]
        public string? BusinessAddress
        {
            get => !string.IsNullOrWhiteSpace(_businessAddress) ? _businessAddress : CompanyAddress;
            set => _businessAddress = value;
        }

        public string? CompanyAddress { get; set; }

        [StringLength(100)]
        public string? GstNumber { get; set; }
    }
}
