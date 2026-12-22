La revocacion de certificados (CRL) la gestiona la Autoridad certificadora (CA).
Para que el cliente revocado (VM2) quede fuera al reiniciar: en server.conf se usa
'crl-verify crl.pem' con la CRL descargada del panel, y en GW una regla nft en la
cadena input que impide que un ping a 10.8.0.1 por la LAN falsee la conexion.
