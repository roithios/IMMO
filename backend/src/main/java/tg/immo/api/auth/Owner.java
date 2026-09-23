package tg.immo.api.auth;

import jakarta.persistence.*;
import lombok.*;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Entity @Table(name = "owners") @Getter @Setter @Builder @NoArgsConstructor @AllArgsConstructor
public class Owner implements UserDetails {
    @Id @GeneratedValue(strategy = GenerationType.UUID) private UUID id;
    @Column(nullable = false, length = 100) private String name;
    @Column(nullable = false, unique = true, length = 20) private String phone;
    @Column(nullable = false) private String passwordHash;
    @Column(nullable = false, updatable = false) @Builder.Default private Instant createdAt = Instant.now();
    @Override public Collection<? extends GrantedAuthority> getAuthorities() { return List.of(new SimpleGrantedAuthority("ROLE_OWNER")); }
    @Override public String getPassword() { return passwordHash; }
    @Override public String getUsername() { return phone; }
}
