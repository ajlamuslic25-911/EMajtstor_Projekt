using EMajstorAPI.Data;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

public class Rezervacija
{
    public int Id { get; set; }
    public DateTime Termin { get; set; }
    public string Status { get; set; } = string.Empty;

    public int MajstorId { get; set; }

    [ForeignKey("MajstorId")]
    public virtual Majstor? Majstor { get; set; }

    public int KorisnikId { get; set; }
    [ForeignKey("KorisnikId")]
    public virtual Korisnik? Korisnik { get; set; }
}