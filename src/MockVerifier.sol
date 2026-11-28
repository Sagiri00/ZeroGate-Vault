// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {IVerifier} from "../src/IVerifier.sol";

contract MockVerifier is IVerifier {
    bool public shouldPass;

    bool public checkInputs;
    bytes32 public expectedThreshold;
    bytes32 public expectedReceiver;
    constructor(bool shouldPass_) {
        shouldPass = shouldPass_;
        
    }

    function setShouldPass(bool value) external {
        shouldPass = value;
    }

    function verify(bytes calldata, bytes32[] calldata publicInputs) external view override returns (bool) {
        if (checkInputs) {
            if (publicInputs.length != 2) return false;
            if (publicInputs[0] != expectedThreshold) return false;
            if (publicInputs[1] != expectedReceiver) return false;
        }
        return shouldPass;
    }

    function setExpectedInputs(bytes32 threshold_, bytes32 receiver_) external {
        checkInputs = true;
        expectedThreshold = threshold_;
        expectedReceiver = receiver_;
    }
}
