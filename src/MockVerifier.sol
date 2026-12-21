// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {IVerifier} from "../src/IVerifier.sol";

contract MockVerifier is IVerifier {
    ///////////////////////
    // State Variable    //
    ///////////////////////

    bool public shouldPass;
    bool public checkInputs;
    bytes32 public expectedThreshold;
    bytes32 public expectedReceiver;

    ///////////////////////
    // Functions         //
    ///////////////////////

    /**
     * Sets whether proof verification should pass by default.
     * @param shouldPass_ Initial verification result.
     */
    constructor(bool shouldPass_) {
        shouldPass = shouldPass_;
    }

    /**
     * Sets whether proof verification should pass.
     * @param value The verification result to use for future proofs.
     */
    function setShouldPass(bool value) external {
        shouldPass = value;
    }

    /**
     * Verifies a proof against the configured mock verification settings.
     * @param publicInputs The public inputs supplied for verification.
     */

    function verify(bytes calldata, bytes32[] calldata publicInputs) external view override returns (bool) {
        if (checkInputs) {
            if (publicInputs.length != 2) return false;
            if (publicInputs[0] != expectedThreshold) return false;
            if (publicInputs[1] != expectedReceiver) return false;
        }
        return shouldPass;
    }

    /**
     * Sets the public inputs that mock proofs must contain.
     * @param threshold_ The expected threshold public input.
     * @param receiver_ The expected receiver public input.
     */

    function setExpectedInputs(bytes32 threshold_, bytes32 receiver_) external {
        checkInputs = true;
        expectedThreshold = threshold_;
        expectedReceiver = receiver_;
    }
}
