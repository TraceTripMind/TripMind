from tripmind.nettoyage import normaliser_nom


def test_retire_les_espaces_en_trop():
    assert normaliser_nom("  tour   eiffel ") == "Tour Eiffel"