//SPDX-License-Identifier: MIT

pragma solidity 0.8.29;

interface IERC20 {
    function totalSupply() external view returns (uint256);

    function balanceOf(address account) external view returns (uint256);

    function transfer(
        address recipient,
        uint256 amount
    ) external returns (bool);

    function allowance(
        address owner,
        address spender
    ) external view returns (uint256);

    function approve(address spender, uint256 amount) external returns (bool);

    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) external returns (bool);

    event Transfer(address indexed from, address indexed to, uint256 value);

    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 value
    );
}

abstract contract Context {
    function _msgSender() internal view virtual returns (address payable) {
        return payable(msg.sender);
    }

    function _msgData() internal view virtual returns (bytes memory) {
        this; // silence state mutability warning without generating bytecode - see https://github.com/ethereum/solidity/issues/2691
        return msg.data;
    }
}

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * The initial owner is set to the address provided by the deployer. This can
 * later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    /**
     * @dev The caller account is not authorized to perform an operation.
     */
    error OwnableUnauthorizedAccount(address account);

    /**
     * @dev The owner is not a valid owner account. (eg. `address(0)`)
     */
    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(
        address indexed previousOwner,
        address indexed newOwner
    );

    /**
     * @dev Initializes the contract setting the address provided by the deployer as the initial owner.
     */
    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if the sender is not the owner.
     */
    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Internal function without access restriction.
     */
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

/**
 * @dev Contract module which provides access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * This extension of the {Ownable} contract includes a two-step mechanism to transfer
 * ownership, where the new owner must call {acceptOwnership} in order to replace the
 * old one. This can help prevent common mistakes, such as transfers of ownership to
 * incorrect accounts, or to contracts that are unable to interact with the
 * permission system.
 *
 * The initial owner is specified at deployment time in the constructor for `Ownable`. This
 * can later be changed with {transferOwnership} and {acceptOwnership}.
 *
 * This module is used through inheritance. It will make available all functions
 * from parent (Ownable).
 */
abstract contract Ownable2Step is Ownable {
    address private _pendingOwner;

    event OwnershipTransferStarted(
        address indexed previousOwner,
        address indexed newOwner
    );

    /**
     * @dev Returns the address of the pending owner.
     */
    function pendingOwner() public view virtual returns (address) {
        return _pendingOwner;
    }

    /**
     * @dev Starts the ownership transfer of the contract to a new account. Replaces the pending transfer if there is one.
     * Can only be called by the current owner.
     *
     * Setting `newOwner` to the zero address is allowed; this can be used to cancel an initiated ownership transfer.
     */
    function transferOwnership(
        address newOwner
    ) public virtual override onlyOwner {
        _pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner(), newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`) and deletes any pending owner.
     * Internal function without access restriction.
     */
    function _transferOwnership(address newOwner) internal virtual override {
        delete _pendingOwner;
        super._transferOwnership(newOwner);
    }

    /**
     * @dev The new owner accepts the ownership transfer.
     */
    function acceptOwnership() public virtual {
        address sender = _msgSender();
        if (pendingOwner() != sender) {
            revert OwnableUnauthorizedAccount(sender);
        }
        _transferOwnership(sender);
    }
}

/**
 * @dev Contract module that helps prevent reentrant calls to a function.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If EIP-1153 (transient storage) is available on the chain you're deploying at,
 * consider using {ReentrancyGuardTransient} instead.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 */
abstract contract ReentrancyGuard {
    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against contract upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero value makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // amount. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;

    uint256 private _status;

    /**
     * @dev Unauthorized reentrant call.
     */
    error ReentrancyGuardReentrantCall();

    constructor() {
        _status = NOT_ENTERED;
    }

    /**
     * @dev Prevents a contract from calling itself, directly or indirectly.
     * Calling a `nonReentrant` function from another `nonReentrant`
     * function is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` function external, and making it call a
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    function _nonReentrantBefore() private {
        // On the first call to nonReentrant, _status will be NOT_ENTERED
        if (_status == ENTERED) {
            revert ReentrancyGuardReentrantCall();
        }

        // Any calls to nonReentrant after this point will fail
        _status = ENTERED;
    }

    function _nonReentrantAfter() private {
        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = NOT_ENTERED;
    }

    /**
     * @dev Returns true if the reentrancy guard is currently set to "entered", which indicates there is a
     * `nonReentrant` function in the call stack.
     */
    function _reentrancyGuardEntered() internal view returns (bool) {
        return _status == ENTERED;
    }
}

/**
 * @dev Contract module which allows children to implement an emergency stop
 * mechanism that can be triggered by an authorized account.
 *
 * This module is used through inheritance. It will make available the
 * modifiers `whenNotPaused` and `whenPaused`, which can be applied to
 * the functions of your contract. Note that they will not be pausable by
 * simply including this module, only once the modifiers are put in place.
 */
abstract contract Pausable is Context {
    bool private _paused;

    /**
     * @dev Emitted when the pause is triggered by `account`.
     */
    event Paused(address account);

    /**
     * @dev Emitted when the pause is lifted by `account`.
     */
    event Unpaused(address account);

    /**
     * @dev The operation failed because the contract is paused.
     */
    error EnforcedPause();

    /**
     * @dev The operation failed because the contract is not paused.
     */
    error ExpectedPause();

    /**
     * @dev Modifier to make a function callable only when the contract is not paused.
     *
     * Requirements:
     *
     * - The contract must not be paused.
     */
    modifier whenNotPaused() {
        _requireNotPaused();
        _;
    }

    /**
     * @dev Modifier to make a function callable only when the contract is paused.
     *
     * Requirements:
     *
     * - The contract must be paused.
     */
    modifier whenPaused() {
        _requirePaused();
        _;
    }

    /**
     * @dev Returns true if the contract is paused, and false otherwise.
     */
    function paused() public view virtual returns (bool) {
        return _paused;
    }

    /**
     * @dev Throws if the contract is paused.
     */
    function _requireNotPaused() internal view virtual {
        if (paused()) {
            revert EnforcedPause();
        }
    }

    /**
     * @dev Throws if the contract is not paused.
     */
    function _requirePaused() internal view virtual {
        if (!paused()) {
            revert ExpectedPause();
        }
    }

    /**
     * @dev Triggers stopped state.
     *
     * Requirements:
     *
     * - The contract must not be paused.
     */
    function _pause() internal virtual whenNotPaused {
        _paused = true;
        emit Paused(_msgSender());
    }

    /**
     * @dev Returns to normal state.
     *
     * Requirements:
     *
     * - The contract must be paused.
     */
    function _unpause() internal virtual whenPaused {
        delete _paused;
        emit Unpaused(_msgSender());
    }
}

contract Kannan is Context, IERC20, Ownable2Step, Pausable, ReentrancyGuard {
    error ZeroAmountNotAllowed();
    error InsufficientBalance();
    error InsufficientAllowance();
    error ERC20InvalidSpender();
    error ERC20InvalidApprover();
    error TransferAmountExceedsAllowance();
    error ZeroTransactionLimitNotAllowed();
    error TransactionLimitTooHigh();
    error ZeroAddressNotAllowed();
    error TransferFailed();
    error InvalidAmount();
    error AddressAlreadyWhitelisted();
    error AddressNotWhitelisted();
    error InvalidFeeWalletAddress();
    error ExceedsMaxTxAmount();
    error FeeCannotBeZero();

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    mapping(address => bool) private _whitelist;

    event FeeWalletUpdated(
        address indexed feeWallet,
        address indexed newFeeWallet
    );
    event TransactionFeeUpdated(
        uint256 indexed previousTransactionFee,
        uint256 indexed newTransactionFee
    );
    event AddedToWhitelist(address indexed account);
    event RemovedFromWhitelist(address indexed account);
    event TransactionLimitUpdated(uint256 oldLimit, uint256 newLimit);
    event ETHWithdrawn(address indexed receiver, uint256 amount);
    event TokenWithdrawn(
        address indexed token,
        address indexed receiver,
        uint256 amount
    );

    string private constant _name = "Kannan";
    string private constant _symbol = "KNN";
    address public feeWallet;
    uint256 private _totalSupply = 1_000_000_000 * 1e18;
    uint256 public transactionFee = 3; // 3%
    uint256 public maxTxAmount = 10_000 * 1e18;
    uint8 private _decimals = 18;

    constructor(address _feeWallet) Ownable(msg.sender) {
        if (_feeWallet == address(0)) revert ZeroAddressNotAllowed();
        address ownerAddress = owner();

        feeWallet = _feeWallet;
        _balances[ownerAddress] = _totalSupply;
        emit Transfer(address(0), ownerAddress, _totalSupply);
    }

    function name() public pure returns (string memory) {
        return _name;
    }

    function symbol() public pure returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    function maxTransactionAmount() public view returns (uint256) {
        return maxTxAmount;
    }

    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }

    function isWhitelisted(address _address) public view returns (bool) {
        return _whitelist[_address];
    }

    function addToWhitelist(address _address) external onlyOwner {
        if (_address == address(0)) revert ZeroAddressNotAllowed();
        if (_whitelist[_address]) revert AddressAlreadyWhitelisted();

        _whitelist[_address] = true;
        emit AddedToWhitelist(_address);
    }

    function removeFromWhitelist(address _address) external onlyOwner {
        if (_address == address(0)) revert ZeroAddressNotAllowed();
        if (!_whitelist[_address]) revert AddressNotWhitelisted();

        delete _whitelist[_address];
        emit RemovedFromWhitelist(_address);
    }

    function transfer(
        address recipient,
        uint256 amount
    ) public override returns (bool) {
        _transfer(_msgSender(), recipient, amount);
        return true;
    }

    function allowance(
        address owner,
        address spender
    ) public view override returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(
        address spender,
        uint256 amount
    ) public override returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }

    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) public override returns (bool) {
        // Check allowance before transfer
        uint256 currentAllowance = _allowances[sender][_msgSender()];
        if (currentAllowance < amount) {
            revert TransferAmountExceedsAllowance();
        }

        // Perform transfer
        _transfer(sender, recipient, amount);

        // Decrease allowance safely
        unchecked {
            _approve(sender, _msgSender(), currentAllowance - amount);
        }

        return true;
    }

    function increaseAllowance(
        address spender,
        uint256 addedValue
    ) public virtual returns (bool) {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender] + addedValue
        );
        return true;
    }

    function decreaseAllowance(
        address spender,
        uint256 subtractedValue
    ) public virtual returns (bool) {
        _approve(
            _msgSender(),
            spender,
            _allowances[_msgSender()][spender] - subtractedValue
        );
        return true;
    }

    function _approve(address owner, address spender, uint256 amount) private {
        if (owner == address(0)) {
            revert ERC20InvalidApprover();
        }
        if (spender == address(0)) {
            revert ERC20InvalidSpender();
        }
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }

    function calculateAmountFromFee(
        uint256 _amount
    ) public view returns (uint256) {
        uint256 calculatedAmount = (_amount * transactionFee) / 100;
        return calculatedAmount;
    }

    function _transfer(
        address _from,
        address _to,
        uint256 _amount
    ) private nonReentrant whenNotPaused {
        // Fail fast checks
        if (_amount == 0) revert ZeroAmountNotAllowed();
        if (_to == address(0)) revert ZeroAddressNotAllowed();
        if (_balances[_from] < _amount) revert InsufficientBalance();

        // Whitelist checks
        bool noFee = isWhitelisted(_from) || isWhitelisted(_to);

        // Transaction limit check
        if (!noFee && _amount > maxTxAmount) revert ExceedsMaxTxAmount();

        // Calculate fee (0 if whitelisted)
        uint256 feeAmount = noFee ? 0 : calculateAmountFromFee(_amount);
        uint256 transferAmount = _amount - feeAmount;

        // Execute transfers
        _balances[_from] -= _amount;
        _balances[_to] += transferAmount;

        if (feeAmount > 0) {
            _balances[feeWallet] += feeAmount;
            emit Transfer(_from, feeWallet, feeAmount);
        }

        emit Transfer(_from, _to, transferAmount);
    }

    // Function to update the fee Wallet (OnlyOwner)
    function updateFeeWallet(address newFeeWallet) external onlyOwner {
        if (newFeeWallet == address(0)) {
            revert ZeroAddressNotAllowed();
        }
        emit FeeWalletUpdated(feeWallet, newFeeWallet);
        feeWallet = newFeeWallet;
    }

    // Function to update the transaction fee (OnlyOwner)
    function updateTransactionFee(
        uint256 newTransactionFee
    ) external onlyOwner {
        if (newTransactionFee == 0) {
            revert FeeCannotBeZero();
        }
        emit TransactionFeeUpdated(transactionFee, newTransactionFee);
        transactionFee = newTransactionFee;
    }

    function updateTransactionLimit(
        uint256 _transactionLimit
    ) public onlyOwner {
        // Check for zero limit
        if (_transactionLimit == 0) revert ZeroTransactionLimitNotAllowed();
        // Check max limit
        if (_transactionLimit > 1e26) revert TransactionLimitTooHigh();
        emit TransactionLimitUpdated(maxTxAmount, _transactionLimit);
        // Update state
        maxTxAmount = _transactionLimit;
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function removeStuckEth(address _receiver) external onlyOwner {
        if (_receiver == address(0)) revert ZeroAddressNotAllowed();
        uint256 balance = address(this).balance;
        if (balance == 0) revert InsufficientBalance();

        payable(_receiver).transfer(balance);
        emit ETHWithdrawn(_receiver, balance);
    }

    function removeStuckToken(
        address _token,
        address _receiver,
        uint256 _amount
    ) external onlyOwner {
        if (_token == address(0) || _receiver == address(0))
            revert ZeroAddressNotAllowed();
        if (_amount == 0) revert InvalidAmount();

        uint256 balance = IERC20(_token).balanceOf(address(this));
        if (balance < _amount) revert InsufficientBalance();

        bool success = IERC20(_token).transfer(_receiver, _amount);
        if (!success) revert TransferFailed();
        emit TokenWithdrawn(_token, _receiver, _amount);
    }

    receive() external payable {}
}
