# eip-cleanup
Generates a list of idle IPs


Detecta Elastic IPs não associados (ociosos) por região.
Uso:
    python eip_cleanup.py              # Verifica apenas a região padrão (us-east-1)
    python eip_cleanup.py --regions us-east-1,sa-east-1 # Verifica múltiplas regiões específicas
