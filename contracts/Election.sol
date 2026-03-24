// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Election {

    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
    }

    address public immutable owner;
    bool public isActive = true;

    mapping(address => bool) public hasVoted;
    mapping(uint256 => Candidate) public candidates;

    uint256 public candidatesCount;
    uint256 public totalVotes;

    // Events (🔥 important for frontend / indexing)
    event Voted(address indexed voter, uint256 indexed candidateId);
    event ElectionEnded();
    event CandidateAdded(uint256 indexed id, string name);

    modifier onlyOwner() {
        require(msg.sender == owner, "ONLY OWNER");
        _;
    }

    modifier electionActive() {
        require(isActive, "ELECTION ENDED");
        _;
    }

    constructor() {
        owner = msg.sender;

        _addCandidate("Candidate 1");
        _addCandidate("Candidate 2");
        _addCandidate("Candidate 3");
    }

    // ----------------------------------------
    // Candidate Management
    // ----------------------------------------

    function _addCandidate(string memory _name) internal {
        candidatesCount++;
        candidates[candidatesCount] = Candidate({
            id: candidatesCount,
            name: _name,
            voteCount: 0
        });

        emit CandidateAdded(candidatesCount, _name);
    }

    // Optional: allow owner to add candidates later
    function addCandidate(string memory _name) external onlyOwner electionActive {
        _addCandidate(_name);
    }

    // ----------------------------------------
    // Voting
    // ----------------------------------------

    function vote(uint256 _candidateId) external electionActive {
        require(!hasVoted[msg.sender], "ALREADY VOTED");
        require(_candidateId > 0 && _candidateId <= candidatesCount, "INVALID CANDIDATE");

        hasVoted[msg.sender] = true;

        candidates[_candidateId].voteCount++;
        totalVotes++;

        emit Voted(msg.sender, _candidateId);
    }

    // ----------------------------------------
    // Admin
    // ----------------------------------------

    function endElection() external onlyOwner electionActive {
        isActive = false;
        emit ElectionEnded();
    }

    // ----------------------------------------
    // View Helpers
    // ----------------------------------------

    function getCandidate(uint256 _id)
        external
        view
        returns (uint256, string memory, uint256)
    {
        require(_id > 0 && _id <= candidatesCount, "INVALID ID");

        Candidate memory c = candidates[_id];
        return (c.id, c.name, c.voteCount);
    }

    function getWinner() external view returns (uint256 winnerId, string memory name, uint256 votes) {
        require(!isActive, "ELECTION STILL ACTIVE");

        uint256 maxVotes = 0;
        uint256 winningId = 0;

        for (uint256 i = 1; i <= candidatesCount; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winningId = i;
            }
        }

        Candidate memory winner = candidates[winningId];
        return (winner.id, winner.name, winner.voteCount);
    }
}
