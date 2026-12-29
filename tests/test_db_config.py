import pytest

from src.db_config import build_connection_string


def test_local_windows_authentication():
    result = build_connection_string({})

    assert "SERVER={localhost}" in result
    assert "Trusted_Connection=yes" in result
    assert "UID=" not in result
    assert "PWD=" not in result


def test_sql_authentication():
    result = build_connection_string({
        "FOREST_SQL_SERVER": "127.0.0.1,1433",
        "FOREST_SQL_USER": "sa",
        "FOREST_SQL_PASSWORD": "ExamplePassword123!",
        "FOREST_SQL_TRUST_CERT": "yes",
    })

    assert "UID={sa}" in result
    assert "PWD={ExamplePassword123!}" in result
    assert "Trusted_Connection=yes" not in result


def test_remote_certificate_validation():
    result = build_connection_string({
        "FOREST_SQL_SERVER": "remote-server"
    })

    assert "TrustServerCertificate=no" in result


@pytest.mark.parametrize("env", [
    {"FOREST_SQL_USER": "sa"},
    {"FOREST_SQL_PASSWORD": "example"},
])
def test_incomplete_credentials(env):
    with pytest.raises(ValueError):
        build_connection_string(env)


def test_invalid_certificate_setting():
    with pytest.raises(ValueError):
        build_connection_string({
            "FOREST_SQL_TRUST_CERT": "invalid"
        })


def test_password_escaping():
    result = build_connection_string({
        "FOREST_SQL_USER": "sa",
        "FOREST_SQL_PASSWORD": "abc;}123!",
    })

    assert "PWD={abc;}}123!}" in result
