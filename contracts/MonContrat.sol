// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MonContrat {

    address public owner;
    uint256 public candidatesCount;

    struct Candidate {
        string name;
        uint256 voteCount;
    }

    mapping(uint256 => Candidate) public candidates;
    mapping(address => uint256) public dernierVote;

    event Voted(address indexed voter, uint256 indexed candidateIndex);

    constructor(string[] memory _names) {
        owner = msg.sender;
        for (uint256 i = 0; i < _names.length; i++) {
            candidates[i] = Candidate(_names[i], 0);
            candidatesCount++;
        }
    }

    function getCandidatesCount() external view returns (uint256) {
        return candidatesCount;
    }

    function getCandidate(uint256 index) external view returns (string memory name, uint256 voteCount) {
        require(index < candidatesCount, "Candidat inexistant");
        Candidate memory c = candidates[index];
        return (c.name, c.voteCount);
    }

    function vote(uint256 candidateIndex) external {
        require(candidateIndex < candidatesCount, "Candidat inexistant");
        require(
            block.timestamp >= dernierVote[msg.sender] + 3 minutes,
            "Attendez 3 minutes entre deux votes"
        );
        candidates[candidateIndex].voteCount++;
        dernierVote[msg.sender] = block.timestamp;
        emit Voted(msg.sender, candidateIndex);
    }

    function getTimeUntilNextVote(address voter) external view returns (uint256) {
        if (block.timestamp >= dernierVote[voter] + 3 minutes) return 0;
        return (dernierVote[voter] + 3 minutes) - block.timestamp;
    }
}