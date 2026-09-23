package tg.immo.api.auth;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service @RequiredArgsConstructor
public class OwnerDetailsService implements UserDetailsService {
    private final OwnerRepository owners;
    @Override public UserDetails loadUserByUsername(String phone) {
        return owners.findByPhone(phone).orElseThrow(() -> new UsernameNotFoundException("Compte introuvable"));
    }
}
