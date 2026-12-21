// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ERC4626} from "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import {IVerifier} from "./IVerifier.sol";

contract ZeroGateVault is ERC4626 {
    ///////////////////////
    // Custom Error      //
    ///////////////////////

    error ZGV_MintDisabled();
    error ZGV_DepositDisabled();
    // error ZGV_UpdateDisabled();
    error ZGV_ProofDenied();
    error ZGV_RecipientNotVerified();
    error ZGV_InvalidPublicInputs();

    ///////////////////////
    // State Variable    //
    ///////////////////////

    mapping(address => bool) public isVerified;
    IVerifier public immutable i_verify;
    uint256 public immutable i_threshold;

    ///////////////////////
    // Functions         //
    ///////////////////////

    /**
     * @param asset_ The underlying ERC20 asset accepted by the vault.
     * @param verifier_ The verifier used to validate zero-knowledge proofs.
     * @param threshold_ The threshold that receivers must meet to be verified.
     */
    constructor(IERC20 asset_, IVerifier verifier_, uint256 threshold_)
        ERC20("ZeroGate Vault Share", "ZGVShare")
        ERC4626(asset_)
    {
        i_verify = verifier_;
        i_threshold = threshold_;
    }

    /**
     * @notice Disables mint function it should never be called and it does not require proof to execute.
     */
    /**
     * @notice Disabled mint function; it should never be called and does not require proof.
     * @param shares The number of vault shares requested.
     * @param receiver The address that would receive the vault shares.
     */
    function mint(uint256 shares, address receiver) public pure override returns (uint256) {
        revert ZGV_MintDisabled();
    }

    /**
     * @notice Disabled deposit function; it does not require proof to execute.
     * @param assets The amount of underlying assets that would be deposited.
     * @param receiver The address that would receive the vault shares.
     */
    function deposit(uint256 assets, address receiver) public pure override returns (uint256) {
        revert ZGV_DepositDisabled();
    }

    /**
     * @notice _update function is use to verify the user then update the state.
     * @param from The address of the account sending or minting the shares.
     * @param to The address of the account receiving or burning the shares.
     * @param value The number of shares to transfer, mint, or burn.
     */
    function _update(address from, address to, uint256 value) internal virtual override {
        bool isTransfer = from != address(0) && to != address(0);
        // bool isTransfer = from != address(0);  /// The test that burns share can get failed.

        if (isTransfer && !isVerified[to]) {
            revert ZGV_RecipientNotVerified();
        }
        super._update(from, to, value); // this line does the real work
    }

    /**
     * @param assets The amount of underlying assets to deposit.
     * @param receiver The address that will receive the vault shares.
     * @param proof The ZK proof verifying that the receiver meets the required threshold.
     */
    function depositWithProof(uint256 assets, address receiver, bytes calldata proof)
        external
        returns (uint256 shares)
    {
        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = bytes32(i_threshold);
        publicInputs[1] = bytes32(uint256(uint160(receiver)));
        if (!i_verify.verify(proof, publicInputs)) {
            revert ZGV_ProofDenied();
        }
        isVerified[receiver] = true;
        shares = super.deposit(assets, receiver);
    }
}
