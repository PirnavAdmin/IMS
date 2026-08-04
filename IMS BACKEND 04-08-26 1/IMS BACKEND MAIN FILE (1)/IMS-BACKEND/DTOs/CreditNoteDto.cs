public class CreditNoteDto
{
    public int ReturnId { get; set; }

    public int CustomerId { get; set; }

    public string CreditNoteNumber { get; set; }

    public decimal Amount { get; set; }

    public decimal? UsedAmount { get; set; }

    public decimal? RemainingAmount { get; set; }

    public string? Status { get; set; }
}
