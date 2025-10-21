// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// ===================================
//  INTERFACES
// ===================================

// Interfaz para el token de pago (ERC-20)
interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
}

// Interfaz mínima para el token NFT (ERC-721)
interface IERC721 {
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function ownerOf(uint256 tokenId) external view returns (address);
}

contract NFTMarketplace {
    
    // ===================================
    //  ESTRUCTURAS Y ESTADO
    // ===================================

    // Estructura para almacenar los detalles de cada listado
    struct Listing {
        uint256 price;           
        address seller;          
        uint256 royaltyFee;      // Porcentaje de regalía (ej. 500 = 5%)
        address royaltyReceiver; 
        bool isListed;           
    }

    // Mapeo: Contrato NFT => Token ID => Detalles del Listado
    mapping(address => mapping(uint256 => Listing)) public s_listings;
    
    // El token ERC-20 usado para todas las transacciones de pago
    address public immutable i_paymentTokenAddress;
    
    // ===================================
    //  EVENTOS
    // ===================================

    event NFTListed(
        address indexed nftContract,
        uint256 indexed tokenId,
        address indexed seller,
        uint256 price
    );
    
    event NFTSold(
        address indexed nftContract,
        uint256 indexed tokenId,
        address indexed buyer,
        uint256 price
    );

    // ===================================
    //  CONSTRUCTOR
    // ===================================

    constructor(address _paymentTokenAddress) {
        i_paymentTokenAddress = _paymentTokenAddress;
    }

    // ===================================
    //  FUNCIONES CORE
    // ===================================

    /// @notice Permite al propietario listar su NFT.
    function listNFT(
        address nftContract,
        uint256 tokenId,
        uint256 price,
        uint256 royaltyFee,
        address royaltyReceiver
    ) public {
        require(price > 0, "Price must be greater than zero");
        require(royaltyFee <= 10000, "Royalty fee too high (max 100%)");
        
        // 1. Seguridad: El vendedor debe ser el dueño del NFT.
        // Se asume que el vendedor ya aprobó el marketplace para gestionar el NFT.
        require(IERC721(nftContract).ownerOf(tokenId) == msg.sender, "Caller is not the owner");

        // 2. Crear el listado
        Listing storage listing = s_listings[nftContract][tokenId];
        listing.price = price;
        listing.seller = msg.sender;
        listing.royaltyFee = royaltyFee;
        listing.royaltyReceiver = royaltyReceiver;
        listing.isListed = true;
        
        // El NFT debe ser transferido al Marketplace para su custodia (asumido externamente).
        
        emit NFTListed(nftContract, tokenId, msg.sender, price);
    }

    /// @notice Permite a un usuario comprar un NFT listado.
    function buyNFT(
        address nftContract,
        uint256 tokenId
    ) public {
        Listing storage listing = s_listings[nftContract][tokenId];
        
        // 1. Validaciones
        require(listing.isListed, "NFT is not currently listed");
        require(msg.sender != listing.seller, "Cannot buy your own NFT");
        
        uint256 totalPrice = listing.price;
        uint256 royaltyFee = listing.royaltyFee;

        IERC20 paymentToken = IERC20(i_paymentTokenAddress);

        // 2. Transferir el pago del Comprador al Marketplace (requiere aprobación previa del ERC20)
        require(paymentToken.transferFrom(msg.sender, address(this), totalPrice), "Payment transfer failed");

        // 3. Calcular y distribuir regalías
        uint256 royaltyAmount = (totalPrice * royaltyFee) / 10000; // 10000 = 100%
        uint256 sellerProceeds = totalPrice - royaltyAmount;

        // a. Pagar al receptor de regalías
        if (royaltyAmount > 0) {
            // Transferir el royalty del Marketplace al receptor
            require(paymentToken.transferFrom(address(this), listing.royaltyReceiver, royaltyAmount), "Royalty payment failed");
        }

        // b. Pagar al vendedor
        // Transferir las ganancias netas del Marketplace al vendedor
        require(paymentToken.transferFrom(address(this), listing.seller, sellerProceeds), "Seller payment failed");
        
        // 4. Transferir el NFT de la custodia del Marketplace al comprador
        IERC721(nftContract).safeTransferFrom(listing.seller, msg.sender, tokenId);

        // 5. Limpiar el listado
        listing.isListed = false;

        emit NFTSold(nftContract, tokenId, msg.sender, totalPrice);
    }
    
    // ===================================
    //  FUNCIONES UTILIDAD
    // ===================================

    /// @notice Permite al vendedor remover su listado (si no se ha vendido).
    function cancelListing(address nftContract, uint256 tokenId) public {
        Listing storage listing = s_listings[nftContract][tokenId];
        
        require(listing.isListed, "NFT is not listed");
        require(listing.seller == msg.sender, "Only seller can cancel listing");
        
        // Transferir el NFT de vuelta al vendedor
        IERC721(nftContract).safeTransferFrom(address(this), msg.sender, tokenId);

        // Limpiar el listado
        listing.isListed = false;
    }
}