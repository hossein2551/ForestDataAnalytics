import os


def odbc_value(value):
    return "{" + value.replace("}", "}}") + "}"


def build_connection_string(environ=None):
    env = os.environ if environ is None else environ

    server = env.get("FOREST_SQL_SERVER", "localhost")
    database = env.get("FOREST_SQL_DATABASE", "ForestAnalyticsDW")
    username = env.get("FOREST_SQL_USER")
    password = env.get("FOREST_SQL_PASSWORD")

    default_trust = "yes" if server == "localhost" else "no"
    trust = env.get("FOREST_SQL_TRUST_CERT", default_trust).lower()

    if trust not in ("yes", "no"):
        raise ValueError("Invalid certificate trust setting")

    if bool(username) != bool(password):
        raise ValueError("SQL username and password must both be provided")

    parts = [
        "DRIVER={ODBC Driver 18 for SQL Server}",
        "SERVER=" + odbc_value(server),
        "DATABASE=" + odbc_value(database),
        "Encrypt=yes",
        "TrustServerCertificate=" + trust,
    ]

    if username:
        parts.append("UID=" + odbc_value(username))
        parts.append("PWD=" + odbc_value(password))
    else:
        parts.append("Trusted_Connection=yes")

    return ";".join(parts) + ";"
