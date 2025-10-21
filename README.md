🖼️ NFTMarketplace.sol: ¡Mi Propia Tienda de Arte Cripto con Regalías Incluidas!

¡Lo logré! Este contrato es la culminación de todo el aprendizaje de tokens y es la base de mi propio marketplace de NFTs. Olvídate de OpenSea por un momento, porque aquí las reglas las pongo yo (bueno, el código). Construí el sistema para gestionar listados, transferencias y la parte más cool de la economía digital: las regalías.

🧠 Lecciones Aprendidas: El Flujo de una Transacción NFT
Este proyecto me enseñó que un marketplace es esencialmente un contrato de lógica que se sienta entre dos contratos de tokens (el ERC-721 para el coleccionable y el ERC-20 para el pago).

1. El Marketplace como Custodio Temporal 🔒
Aprobación Previa: Antes de listar, el dueño del NFT debe darle permiso (usando approve en el contrato ERC-721) a mi Marketplace. Una vez listado, el NFT idealmente se transfiere y queda temporalmente bajo la custodia del contrato, esperando un comprador.

La Estructura Listing: Usé una struct para almacenar todos los detalles esenciales de cada NFT listado: el precio, el vendedor, la dirección de las regalías y, crucialmente, si isListed es true. Esto es el "catálogo" de mi tienda.

2. La Coreografía de la Compra (buyNFT) 🕺
Una compra no es solo una transferencia; es una secuencia coreografiada con múltiples pasos que garantiza que todos reciban lo que les corresponde:

Pago del Comprador (ERC-20): El comprador primero debe aprobar que el Marketplace gaste sus tokens de pago. El contrato usa transferFrom para mover el dinero del comprador al Marketplace.

Cálculo de Regalías (¡La Parte Genial!): Aquí entra la economía. El precio total se divide en dos:

Regalía: Calculé el porcentaje (royaltyFee) y lo envié directamente al royaltyReceiver (el artista/creador).

Ganancia del Vendedor: El resto del dinero va al seller.

Transferencia de NFT (ERC-721): Una vez que todos son pagados, el NFT se transfiere de la custodia del Marketplace al nuevo dueño usando safeTransferFrom.

Limpieza: Finalmente, el listado se borra (isListed = false). ¡La transacción está cerrada!

3. Gestión de Roles y Cancelaciones
Listar: Solo el dueño actual del NFT puede llamar a listNFT.

Cancelar: Solo el vendedor original puede llamar a cancelListing. Si cancela, el NFT se transfiere de vuelta a su billetera.

¡Con este contrato, entendí cómo se crea la economía dentro de los ecosistemas NFT, controlando el flujo de fondos y asegurando que los creadores siempre obtengan su porcentaje de las ventas secundarias! ¡Que empiece la caza de coleccionables! 🎨✨