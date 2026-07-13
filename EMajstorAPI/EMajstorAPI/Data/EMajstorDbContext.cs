using Microsoft.EntityFrameworkCore;

namespace EMajstorAPI.Data
{
    public class EMajstorDbContext : DbContext
    {
        public EMajstorDbContext(DbContextOptions<EMajstorDbContext> options) : base(options) { }

        
        public DbSet<Korisnik> Korisnici { get; set; }
        public DbSet<Majstor> Majstori { get; set; }
        public DbSet<Usluga> Usluge { get; set; }
        public DbSet<Rezervacija> Rezervacije { get; set; }
        public DbSet<Recenzija> Recenzije { get; set; }
        public DbSet<Termin> Termini { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            modelBuilder.Entity<Rezervacija>()
                .HasOne(r => r.Majstor)
                .WithMany() 
                .HasForeignKey(r => r.MajstorId);

            modelBuilder.Entity<Rezervacija>()
                .HasOne(r => r.Korisnik)
                .WithMany() 
                .HasForeignKey(r => r.KorisnikId);
        }
    }
}