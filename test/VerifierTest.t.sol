// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {HonkVerifier} from "../src/Verifier.sol";

contract VerifierTest is Test {
    HonkVerifier verifier;

    error ZGV_ProofDenied();

    function setUp() public {
        // TODO 1: create a new HonkVerifier and store it in `verifier`
        verifier = new HonkVerifier();
    }

    function test_validProofVerifies() public view {

        bytes memory proof = vm.readFileBinary(
            "score_check/target/proof/proof"
        );

        bytes memory raw = vm.readFileBinary(
            "score_check/target/proof/public_inputs"
        );
        require(raw.length == 64, "unexpected public_inputs length");
        bytes32[2] memory decoded = abi.decode(raw, (bytes32[2]));
        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = decoded[0];           // Threshold
        publicInputs[1] = decoded[1];           // Receiver
        
        assertTrue(verifier.verify(proof, publicInputs));
    }

    function test_swappedPublicInputsRevert() public {
        bytes memory proof = vm.readFileBinary(
            "score_check/target/proof/proof"
        );

        bytes memory raw = vm.readFileBinary(
            "score_check/target/proof/public_inputs"
        );
        require(raw.length == 64, "unexpected public_inputs length");
        bytes32[2] memory decoded = abi.decode(raw, (bytes32[2]));
        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = decoded[1];           // Threshold
        publicInputs[1] = decoded[0];           // Receiver
        vm.expectRevert();
        verifier.verify(proof, publicInputs);
    }

    function test_wrongThreshold() public {
               bytes memory proof = vm.readFileBinary(
            "score_check/target/proof/proof"
        );

        bytes memory raw = vm.readFileBinary(
            "score_check/target/proof/public_inputs"
        );
        require(raw.length == 64, "unexpected public_inputs length");
        bytes32[2] memory decoded = abi.decode(raw, (bytes32[2]));
        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = bytes32(uint256(801));           // Threshold
        publicInputs[1] = decoded[1];                      // Receiver
        vm.expectRevert();
        verifier.verify(proof, publicInputs);
    }

    function test_wrongReceiver() public {
        bytes memory proof = vm.readFileBinary(
            "score_check/target/proof/proof"
        );

        bytes memory raw = vm.readFileBinary(
            "score_check/target/proof/public_inputs"
        );
        require(raw.length == 64, "unexpected public_inputs length");
        bytes32[2] memory decoded = abi.decode(raw, (bytes32[2]));
        bytes32[] memory publicInputs = new bytes32[](2);
        publicInputs[0] = decoded[0];                                    // Threshold
        publicInputs[1] = bytes32(uint256(0xBEEF));                      // Receiver
        vm.expectRevert();
        verifier.verify(proof, publicInputs);
    }
}
