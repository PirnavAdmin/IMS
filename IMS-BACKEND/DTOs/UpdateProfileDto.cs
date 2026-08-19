using System.ComponentModel.DataAnnotations;

namespace IMSBackend.DTOs
{
    public class UpdateProfileDto
    {
        [Required(ErrorMessage = "Name is required.")]
        [StringLength(
            100,
            MinimumLength = 2,
            ErrorMessage = "Name must be between 2 and 100 characters."
        )]
        [RegularExpression(
            @"^[A-Za-z\s]+$",
            ErrorMessage = "Name can contain only letters and spaces."
        )]
        public string Name { get; set; } = string.Empty;

        [Required(ErrorMessage = "Email is required.")]
        [EmailAddress(ErrorMessage = "Please enter a valid email address.")]
        public string Email { get; set; } = string.Empty;

        [Phone(ErrorMessage = "Please enter a valid phone number.")]
        public string? PhoneNumber { get; set; }

        public string? EmployeeId { get; set; }

        public string? Department { get; set; }

        public string? Warehouse { get; set; }

        public string? ProfilePhoto { get; set; }
    }
}