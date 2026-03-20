function ber = ber_theoretical(snr_dB, tip_modulatie)
%% BER_THEORETICAL - Calculeaza BER-ul teoretic pentru diverse modulatii
%  ========================================================================
%  Returneaza rata de eroare pe bit (BER) teoretica pentru schema de
%  modulatie specificata, la SNR-ul dat. Formulele sunt pentru canal AWGN.
%
%  Intrari:
%    snr_dB         - SNR in dB (poate fi scalar sau vector)
%    tip_modulatie  - String: 'BPSK', 'QPSK', '16QAM', '64QAM'
%
%  Iesiri:
%    ber            - BER-ul teoretic (aceeasi dimensiune ca snr_dB)
%
%  Formule utilizate:
%    BPSK:   BER = Q(sqrt(2*SNR)) = (1/2)*erfc(sqrt(SNR))
%    QPSK:   BER = Q(sqrt(2*SNR)) = (1/2)*erfc(sqrt(SNR))
%    16-QAM: BER ~ (3/4)*erfc(sqrt(SNR/10))  [aproximare]
%    64-QAM: BER ~ (7/12)*erfc(sqrt(SNR/42)) [aproximare]
%
%  Nota: Q(x) = (1/2)*erfc(x/sqrt(2))
%
%  Exemplu:
%    ber = ber_theoretical(0:2:30, 'QPSK');
%  ========================================================================

    % Convertim SNR din dB in liniar
    snr_lin = 10.^(snr_dB / 10);

    switch upper(tip_modulatie)

        case 'BPSK'
            %% BPSK - BER = Q(sqrt(2*SNR))
            % Q(x) = 0.5 * erfc(x/sqrt(2))
            % => BER = 0.5 * erfc(sqrt(2*SNR)/sqrt(2)) = 0.5 * erfc(sqrt(SNR))
            ber = 0.5 * erfc(sqrt(snr_lin));

        case 'QPSK'
            %% QPSK - BER = Q(sqrt(2*SNR))
            % Identic cu BPSK datorita maparii Gray (fiecare bit vede
            % acelasi SNR per bit ca BPSK)
            ber = 0.5 * erfc(sqrt(snr_lin));

        case '16QAM'
            %% 16-QAM - BER ~ (3/4) * erfc(sqrt(SNR/10))
            % Aproximare bazata pe formula generala pentru M-QAM:
            % BER ~ (2/log2(M)) * (1 - 1/sqrt(M)) * erfc(sqrt(3*SNR/(2*(M-1))))
            % Pentru M=16: BER ~ (3/4) * erfc(sqrt(SNR/10))
            ber = (3/4) * erfc(sqrt(snr_lin / 10));

        case '64QAM'
            %% 64-QAM - BER ~ (7/12) * erfc(sqrt(SNR/42))
            % Pentru M=64: BER ~ (7/12) * erfc(sqrt(SNR/42))
            ber = (7/12) * erfc(sqrt(snr_lin / 42));

        otherwise
            error('Tip de modulatie necunoscut: %s', tip_modulatie);
    end

    % Asiguram ca BER este intre 0 si 0.5
    ber = max(0, min(0.5, ber));

end
