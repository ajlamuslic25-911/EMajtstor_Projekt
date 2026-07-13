using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EMajstorAPI.Migrations
{
    
    public partial class DodajRezervacije : Migration
    {
        
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "Datum",
                table: "Rezervacije",
                newName: "Termin");

            migrationBuilder.AddColumn<string>(
                name: "Status",
                table: "Rezervacije",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.CreateIndex(
                name: "IX_Rezervacije_KorisnikId",
                table: "Rezervacije",
                column: "KorisnikId");

            migrationBuilder.CreateIndex(
                name: "IX_Rezervacije_MajstorId",
                table: "Rezervacije",
                column: "MajstorId");

            migrationBuilder.AddForeignKey(
                name: "FK_Rezervacije_Korisnici_KorisnikId",
                table: "Rezervacije",
                column: "KorisnikId",
                principalTable: "Korisnici",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Rezervacije_Majstori_MajstorId",
                table: "Rezervacije",
                column: "MajstorId",
                principalTable: "Majstori",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Rezervacije_Korisnici_KorisnikId",
                table: "Rezervacije");

            migrationBuilder.DropForeignKey(
                name: "FK_Rezervacije_Majstori_MajstorId",
                table: "Rezervacije");

            migrationBuilder.DropIndex(
                name: "IX_Rezervacije_KorisnikId",
                table: "Rezervacije");

            migrationBuilder.DropIndex(
                name: "IX_Rezervacije_MajstorId",
                table: "Rezervacije");

            migrationBuilder.DropColumn(
                name: "Status",
                table: "Rezervacije");

            migrationBuilder.RenameColumn(
                name: "Termin",
                table: "Rezervacije",
                newName: "Datum");
        }
    }
}
