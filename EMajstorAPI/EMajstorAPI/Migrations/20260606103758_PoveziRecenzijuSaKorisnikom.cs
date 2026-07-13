using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EMajstorAPI.Migrations
{
    
    public partial class PoveziRecenzijuSaKorisnikom : Migration
    {
        
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_Recenzije_KorisnikId",
                table: "Recenzije",
                column: "KorisnikId");

            migrationBuilder.AddForeignKey(
                name: "FK_Recenzije_Korisnici_KorisnikId",
                table: "Recenzije",
                column: "KorisnikId",
                principalTable: "Korisnici",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Recenzije_Korisnici_KorisnikId",
                table: "Recenzije");

            migrationBuilder.DropIndex(
                name: "IX_Recenzije_KorisnikId",
                table: "Recenzije");
        }
    }
}
