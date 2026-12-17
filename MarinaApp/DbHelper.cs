using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace MarinaApp
{
    /// <summary>
    /// Tüm veritabanı erişimi stored procedure çağrılarıyla yapılır.
    /// Arayüzde çıplak SQL (SELECT/INSERT/UPDATE/DELETE) kullanılmaz.
    /// </summary>
    public static class DbHelper
    {
        // Windows kimlik doğrulaması (Integrated Security) ile yerel SQL Server'a bağlanır.
        public const string ConnectionString =
            @"Data Source=localhost;Initial Catalog=MarinaDB;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=10;";

        public static DataTable GetTable(string procedure, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(procedure, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandTimeout = 30;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                using (var adapter = new SqlDataAdapter(cmd))
                {
                    var table = new DataTable();
                    adapter.Fill(table);
                    return table;
                }
            }
        }

        /// <summary>Lookup combo kutusu için tabloyu hazırlar: "ID - Ad" biçiminde Gorunen sütunu ekler.</summary>
        public static DataTable LoadLookup(FieldDef field)
        {
            var table = GetTable(field.LookupProc);
            table.Columns.Add("Gorunen", typeof(string));

            foreach (DataRow row in table.Rows)
            {
                string value = Convert.ToString(row[field.LookupValueMember]);
                var parts = new List<string>();
                if (field.LookupDisplayMembers != null)
                {
                    foreach (var member in field.LookupDisplayMembers)
                    {
                        if (!table.Columns.Contains(member)) continue;
                        var v = row[member];
                        if (v != null && v != DBNull.Value)
                            parts.Add(Convert.ToString(v));
                    }
                }
                row["Gorunen"] = value + " - " + string.Join(" - ", parts.ToArray());
            }
            return table;
        }
    }
}
