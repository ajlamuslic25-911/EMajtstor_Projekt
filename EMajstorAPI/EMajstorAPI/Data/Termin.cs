using System.ComponentModel.DataAnnotations;

namespace EMajstorAPI.Data
{
    public class Termin
    {
        [Key]
        public int Id { get; set; }
        public int MajstorId { get; set; }
        public int KorisnikId { get; set; }
        public DateTime Datum { get; set; }
    }
}