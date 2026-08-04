public class ExchangeDto
{
    public int ReturnId { get; set; }

    public int CustomerId { get; set; }

    public int OldProductId { get; set; }

    public decimal OldQty { get; set; }

    public int NewProductId { get; set; }

    public decimal NewQty { get; set; }

    public string? Status { get; set; }
}