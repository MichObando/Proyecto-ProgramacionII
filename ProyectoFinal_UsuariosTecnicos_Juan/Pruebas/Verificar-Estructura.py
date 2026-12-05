"""Auditoría estática reproducible. Python 3, biblioteca estándar. No ejecuta SQL ni ASPX."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

raiz = Path(__file__).resolve().parents[1]
def leer(ruta):
    return (raiz / ruta).read_text(encoding='utf-8-sig')

ns = {'m': 'http://schemas.microsoft.com/developer/msbuild/2003'}
for capa in ['CapaDatos', 'CapaLogica', 'CapaPresentacion']:
    proyecto = ET.fromstring(leer(capa + '/' + capa + '.csproj'))
    assert proyecto.find('.//m:TargetFrameworkVersion', ns).text == 'v4.8'
    for item in proyecto.findall('.//m:Compile', ns) + proyecto.findall('.//m:Content', ns):
        assert (raiz / capa / item.attrib['Include'].replace('\\', '/')).is_file(), item.attrib
    print('OK: referencias a archivos de ' + capa)

ET.fromstring(leer('CapaPresentacion/Web.config'))
sql = leer('SQL/02_Procedimientos.sql')
creados = re.findall(r'CREATE PROCEDURE dbo\.(SP_\w+)', sql)
assert len(creados) == len(set(creados)) == 8
llamados = []
for plural, singular in [('Usuarios', 'Usuario'), ('Tecnicos', 'Tecnico')]:
    logica = leer('CapaLogica/' + plural + '_Logica.cs')
    llamados += re.findall(r'"dbo\.(SP_\w+)"', logica)
    aspx = leer('CapaPresentacion/' + plural + '.aspx')
    codigo = leer('CapaPresentacion/' + plural + '.aspx.cs')
    designer = leer('CapaPresentacion/' + plural + '.aspx.designer.cs')
    for evento in re.findall(r'On(?:Click|SelectedIndexChanged)="(\w+)"', aspx):
        assert re.search(r'void\s+' + evento + r'\s*\(', codigo), evento
    ids = set(re.findall(r'\bID="(\w+)"', aspx))
    for control in re.findall(r'WebControls\.\w+\s+(\w+);', designer):
        assert control in ids, control
    assert 'DataKeyNames="' + singular + 'ID"' in aspx
    assert 'if (!IsPostBack)' in codigo
    for columna, tamano in re.findall(r'DBconn.Texto\("@(\w+)", (\d+),', logica):
        assert re.search(r'@' + columna + r' NVARCHAR\(' + tamano + r'\)', sql)
        assert re.search(r'ID="txt' + columna + r'" runat="server" MaxLength="' + tamano + r'"', aspx)
    print('OK: eventos, controles, llave y longitudes de ' + plural)
assert set(llamados) == set(creados)
for carpeta in ['CapaLogica', 'CapaPresentacion']:
    for archivo in (raiz/carpeta).rglob('*.cs'):
        assert not re.search(r'\b(SELECT\s+.+\s+FROM|INSERT\s+INTO|DELETE\s+FROM|UPDATE\s+dbo\.)', archivo.read_text(encoding='utf-8-sig'), re.I)
db = leer('CapaLogica/DBconn.cs')
assert 'CommandType.StoredProcedure' in db and 'ParameterDirection.ReturnValue' in db
assert 'using (var conexion' in db and 'using (var comando' in db
print('OK: ocho procedimientos coinciden con ADO.NET; sin CRUD incrustado en C#')
print('Auditoria estatica correcta. No sustituye compilacion ASPX ni pruebas SQL o de navegador.')
