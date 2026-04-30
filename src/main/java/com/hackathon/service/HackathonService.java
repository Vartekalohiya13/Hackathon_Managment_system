package com.hackathon.service;

import com.hackathon.model.Hackathon;
import com.hackathon.repository.HackathonRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class HackathonService {
    
    @Autowired
    private HackathonRepository hackathonRepository;
    
    public List<Hackathon> getAllHackathons() {
        return hackathonRepository.findAll();
    }
    
    public Optional<Hackathon> getHackathonById(Long id) {
        return hackathonRepository.findById(id);
    }
    
    public Hackathon createHackathon(Hackathon hackathon) {
        return hackathonRepository.save(hackathon);
    }
    
    public Hackathon updateHackathon(Long id, Hackathon hackathonDetails) {
        Hackathon hackathon = hackathonRepository.findById(id)
            .orElseThrow(() -> new RuntimeException("Hackathon not found with id: " + id));
        
        hackathon.setName(hackathonDetails.getName());
        hackathon.setDescription(hackathonDetails.getDescription());
        hackathon.setStartDate(hackathonDetails.getStartDate());
        hackathon.setEndDate(hackathonDetails.getEndDate());
        hackathon.setOrganizer(hackathonDetails.getOrganizer());
        hackathon.setMaxParticipants(hackathonDetails.getMaxParticipants());
        hackathon.setStatus(hackathonDetails.getStatus());
        
        return hackathonRepository.save(hackathon);
    }
    
    public void deleteHackathon(Long id) {
        hackathonRepository.deleteById(id);
    }
    
    public List<Hackathon> getHackathonsByStatus(String status) {
        return hackathonRepository.findByStatus(status);
    }
}
