package tg.immo.api.auth;

import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import static tg.immo.api.auth.AuthDtos.*;

@Service @RequiredArgsConstructor
public class AuthService {
    private final OwnerRepository owners; private final PasswordEncoder encoder; private final JwtService jwt; private final AuthenticationManager authentication;
    @Transactional public AuthResponse register(RegisterRequest request) {
        String phone = request.phone().replace(" ", "");
        if (owners.existsByPhone(phone)) throw new IllegalArgumentException("Ce numéro est déjà utilisé");
        Owner owner = owners.save(Owner.builder().name(request.name().trim()).phone(phone).passwordHash(encoder.encode(request.password())).build());
        return response(owner);
    }
    public AuthResponse login(LoginRequest request) {
        authentication.authenticate(new UsernamePasswordAuthenticationToken(request.phone(), request.password()));
        return response(owners.findByPhone(request.phone()).orElseThrow());
    }
    private AuthResponse response(Owner owner) { return new AuthResponse(jwt.generate(owner), owner.getId(), owner.getName(), owner.getPhone()); }
}
