package tg.immo.api.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.UUID;

public final class AuthDtos {
    private AuthDtos() {}
    public record RegisterRequest(@NotBlank @Size(max=100) String name,
                                  @NotBlank @Pattern(regexp="^\\+?[0-9]{8,15}$") String phone,
                                  @NotBlank @Size(min=6, max=72) String password) {}
    public record LoginRequest(@NotBlank @Pattern(regexp="^\\+?[0-9]{8,15}$") String phone, @NotBlank String password) {}
    public record AuthResponse(String token, UUID ownerId, String name, String phone) {}
}
