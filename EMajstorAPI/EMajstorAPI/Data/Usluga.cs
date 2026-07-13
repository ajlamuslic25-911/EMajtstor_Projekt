using System.ComponentModel.DataAnnotations.Schema;

public class Usluga
{
    public int Id { get; set; }
    public string? Naziv { get; set; }
    [Column(TypeName = "decimal(18, 2)")]
    public decimal Cijena { get; set; }
}