function h = channel_model(~, SNR_mediu_dB, fd, fs, num_blocuri)
%% CHANNEL_MODEL - Model de canal Rayleigh fading + AWGN
%  ========================================================================
%  Genereaza coeficientii de fading Rayleigh corelati in timp folosind
%  metoda filtrarii (bazata pe modelul Jakes/Clarke).
%
%  Intrari:
%    ~              - Nefolosit (pentru compatibilitate)
%    SNR_mediu_dB   - SNR-ul mediu al canalului [dB]
%    fd             - Frecventa Doppler maxima [Hz]
%    fs             - Frecventa de esantionare [Hz]
%    num_blocuri    - Numarul de blocuri (esantioane) de generat
%
%  Iesiri:
%    h              - Vector de coeficienti complexi ai canalului (1 x num_blocuri)
%                     Puterea medie normalizata la 1
%
%  Modelul:
%    Canal Rayleigh fading cu spectru Doppler Jakes
%    h(t) = h_I(t) + j*h_Q(t), unde h_I, h_Q sunt procese gaussiene
%    corelate temporal conform spectrului Doppler
%  ========================================================================

    %% Parametri
    % Factorul de normalizare Doppler
    fd_norm = fd / fs;

    % Verificare parametru Doppler
    if fd_norm >= 0.5
        warning('Frecventa Doppler normalizata (%.3f) depaseste limita Nyquist!', fd_norm);
        fd_norm = 0.45;
    end

    %% Generare fading Rayleigh corelat in timp
    % Metoda: Filtrarea zgomotului gaussian alb prin filtru Doppler

    if fd_norm > 0
        % Folosim metoda sumei de sinusoide (Sum of Sinusoids - SoS)
        % Varianta simplificata a modelului Jakes

        % Numarul de oscilatori
        N_osc = 32;

        % Generam coeficientii canalului
        h_I = zeros(1, num_blocuri);
        h_Q = zeros(1, num_blocuri);

        % Fazele initiale aleatoare
        phi = 2 * pi * rand(1, N_osc);
        psi = 2 * pi * rand(1, N_osc);

        % Unghiurile de sosire
        alpha_n = (2*pi*(1:N_osc) - pi + rand(1,N_osc)*0.1) / (4*N_osc);

        % Generare esantioane
        t = (0:num_blocuri-1) / fs;

        for n = 1:N_osc
            h_I = h_I + cos(2*pi*fd*cos(alpha_n(n))*t + phi(n));
            h_Q = h_Q + sin(2*pi*fd*cos(alpha_n(n))*t + psi(n));
        end

        % Normalizare
        h_I = h_I / sqrt(N_osc);
        h_Q = h_Q / sqrt(N_osc);

        % Coeficientul complex al canalului
        h = h_I + 1j * h_Q;

    else
        % Fara fading (canal static Rayleigh)
        h_I = randn(1, num_blocuri) / sqrt(2);
        h_Q = randn(1, num_blocuri) / sqrt(2);
        h = h_I + 1j * h_Q;
    end

    %% Normalizare putere medie la 1
    % Asiguram ca E[|h|^2] = 1
    putere_medie = mean(abs(h).^2);
    h = h / sqrt(putere_medie);

end
