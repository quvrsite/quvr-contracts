// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// @title QuiverReferralRegistry
/// @notice Tracks referral relationships and off-chain-computed point totals for the
///         Quiver ecosystem. This contract deliberately holds NO funds and has NO
///         token-minting or transfer authority — it is a pure record-keeping registry.
///         Points are written by a trusted, rate-limited backend role (`POINTS_WRITER`),
///         not computed on-chain, so this contract cannot be used to move value on its
///         own even if compromised.
/// @dev    UNAUDITED. This is a starting scaffold, not a production-ready contract.
///         Get an independent security review before deploying anywhere real value or
///         reputation depends on it, and before granting POINTS_WRITER to any address.
contract QuiverReferralRegistry {
    address public owner;

    /// @notice Address allowed to record points (expected to be a backend service key,
    ///         itself gated by Quiver's own auth/rate-limiting — see docs/).
    address public pointsWriter;

    /// @notice referee => referrer. Set once; cannot be overwritten to prevent
    ///         referral-hijacking after the fact.
    mapping(address => address) public referrerOf;

    /// @notice Cumulative points per address. Informational only — this contract does
    ///         not gate any privileges or payouts based on this value.
    mapping(address => uint256) public points;

    event ReferralRegistered(address indexed referee, address indexed referrer);
    event PointsGranted(address indexed account, uint256 amount, uint256 newTotal, string reason);
    event PointsWriterUpdated(address indexed oldWriter, address indexed newWriter);
    event OwnerUpdated(address indexed oldOwner, address indexed newOwner);

    error NotOwner();
    error NotPointsWriter();
    error ZeroAddress();
    error AlreadyReferred();
    error SelfReferral();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyPointsWriter() {
        if (msg.sender != pointsWriter) revert NotPointsWriter();
        _;
    }

    constructor(address _pointsWriter) {
        if (_pointsWriter == address(0)) revert ZeroAddress();
        owner = msg.sender;
        pointsWriter = _pointsWriter;
        emit OwnerUpdated(address(0), msg.sender);
        emit PointsWriterUpdated(address(0), _pointsWriter);
    }

    /// @notice Registers `msg.sender` as referred by `referrer`. Can only be called once
    ///         per address, and self-referral is blocked.
    function registerReferral(address referrer) external {
        if (referrer == address(0)) revert ZeroAddress();
        if (referrer == msg.sender) revert SelfReferral();
        if (referrerOf[msg.sender] != address(0)) revert AlreadyReferred();

        referrerOf[msg.sender] = referrer;
        emit ReferralRegistered(msg.sender, referrer);
    }

    /// @notice Grants points to `account`. Only callable by the trusted backend writer
    ///         role — points are computed off-chain from real product activity, this
    ///         function just persists the result on-chain for transparency.
    function grantPoints(address account, uint256 amount, string calldata reason) external onlyPointsWriter {
        if (account == address(0)) revert ZeroAddress();
        points[account] += amount;
        emit PointsGranted(account, amount, points[account], reason);
    }

    function setPointsWriter(address newWriter) external onlyOwner {
        if (newWriter == address(0)) revert ZeroAddress();
        emit PointsWriterUpdated(pointsWriter, newWriter);
        pointsWriter = newWriter;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnerUpdated(owner, newOwner);
        owner = newOwner;
    }
}
