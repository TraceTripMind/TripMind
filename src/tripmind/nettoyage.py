

def normaliser_nom(nom: str) -> str:
    """Nettoie le nom d'un lieu : retire les espaces en trop et met une majuscule."""
    return " ".join(nom.split()).title()