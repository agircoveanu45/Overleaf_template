function [tip_modulatie, bps] = select_modulation(snr_estimat_dB, praguri)
%% SELECT_MODULATION - Selectia adaptiva a schemei de modulatie
%  ========================================================================
%  Selecteaza schema de modulatie optima pe baza SNR-ului estimat si
%  a pragurilor predefinite. Algoritmul urmareste maximizarea throughput-ului
%  mentinand BER-ul sub o limita acceptabila.
%
%  Intrari:
%    snr_estimat_dB - SNR-ul instantaneu estimat [dB]
%    praguri        - Vector de 3 praguri [prag_QPSK, prag_16QAM, prag_64QAM]
%                     Exemplu: [7, 14, 20]
%
%  Iesiri:
%    tip_modulatie  - String cu tipul modulatiei: 'BPSK', 'QPSK', '16QAM', '64QAM'
%    bps            - Numarul de biti per simbol (1, 2, 4, 6)
%
%  Reguli de selectie:
%    SNR < prag_QPSK  (7 dB)  -> BPSK   (1 bit/simbol)  - robustete maxima
%    SNR < prag_16QAM (14 dB) -> QPSK   (2 biti/simbol)  - compromis bun
%    SNR < prag_64QAM (20 dB) -> 16-QAM (4 biti/simbol)  - eficienta buna
%    SNR >= prag_64QAM         -> 64-QAM (6 biti/simbol)  - throughput maxim
%
%  Exemplu:
%    [mod, bps] = select_modulation(15.5, [7, 14, 20]);
%    % Returneaza: mod = '16QAM', bps = 4
%  ========================================================================

    % Extragem pragurile
    prag_QPSK  = praguri(1);   % Pragul BPSK -> QPSK
    prag_16QAM = praguri(2);   % Pragul QPSK -> 16-QAM
    prag_64QAM = praguri(3);   % Pragul 16-QAM -> 64-QAM

    % Selectia schemei de modulatie pe baza SNR-ului
    if snr_estimat_dB < prag_QPSK
        % SNR scazut -> folosim modulatia cea mai robusta
        tip_modulatie = 'BPSK';
        bps = 1;

    elseif snr_estimat_dB < prag_16QAM
        % SNR moderat -> compromis intre robustete si eficienta
        tip_modulatie = 'QPSK';
        bps = 2;

    elseif snr_estimat_dB < prag_64QAM
        % SNR bun -> eficienta spectrala crescuta
        tip_modulatie = '16QAM';
        bps = 4;

    else
        % SNR ridicat -> throughput maxim
        tip_modulatie = '64QAM';
        bps = 6;
    end

end
