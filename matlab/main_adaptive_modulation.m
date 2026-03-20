%% ========================================================================
%  SIMULARE MODULATIE ADAPTIVA - Script Principal
%  ========================================================================
%  Acest script simuleaza o schema de modulatie adaptiva intr-un canal
%  wireless cu fading Rayleigh variabil in timp. Se selecteaza automat
%  schema de modulatie optima (BPSK, QPSK, 16-QAM, 64-QAM) in functie
%  de SNR-ul instantaneu estimat.
%
%  Autor: Simulare pentru lucrare de licenta
%  Data:  2026
%  ========================================================================

clear; clc; close all;

%% ===================== PARAMETRI CONFIGURABILI ==========================

% Parametri generali ai simularii
num_blocuri      = 500;          % Numarul total de blocuri transmise
biti_per_bloc    = 1200;         % Numarul de biti per bloc (multiplu de 12)
SNR_mediu_dB     = 18;           % SNR-ul mediu al canalului [dB]

% Parametri fading Rayleigh
fd               = 50;           % Frecventa Doppler maxima [Hz]
fs               = 1000;         % Frecventa de esantionare [Hz]

% Praguri de comutare intre scheme de modulatie [dB]
prag_QPSK        = 7;            % Sub 7 dB  -> BPSK
prag_16QAM       = 14;           % 7-14 dB   -> QPSK
prag_64QAM       = 20;           % 14-20 dB  -> 16-QAM
                                  % >= 20 dB   -> 64-QAM

praguri = [prag_QPSK, prag_16QAM, prag_64QAM];

% Seed pentru reproducibilitate
rng(42);

%% ===================== INITIALIZARE VECTORI =============================

% Vectori pentru stocarea rezultatelor
snr_instantaneu   = zeros(1, num_blocuri);  % SNR instantaneu per bloc
mod_selectata     = cell(1, num_blocuri);   % Tipul modulatiei selectate
biti_per_simbol   = zeros(1, num_blocuri);  % Biti/simbol per bloc
ber_adaptiv       = zeros(1, num_blocuri);  % BER adaptiv per bloc
throughput_adaptiv = zeros(1, num_blocuri); % Throughput adaptiv per bloc
timp               = (1:num_blocuri);        % Axa de timp (indexul blocului)

% Vectori pentru modulatie fixa (comparatie)
ber_fix_bpsk   = zeros(1, num_blocuri);
ber_fix_qpsk   = zeros(1, num_blocuri);
ber_fix_16qam  = zeros(1, num_blocuri);
ber_fix_64qam  = zeros(1, num_blocuri);
tput_fix_bpsk  = zeros(1, num_blocuri);
tput_fix_qpsk  = zeros(1, num_blocuri);
tput_fix_16qam = zeros(1, num_blocuri);
tput_fix_64qam = zeros(1, num_blocuri);

%% ===================== GENERARE COEFICIENTI CANAL =======================
% Generam coeficientii de fading Rayleigh pentru toate blocurile
% Folosim modelul Jakes pentru a genera fading variabil in timp

% Generare fading Rayleigh corelat in timp
h_fading = channel_model([], SNR_mediu_dB, fd, fs, num_blocuri);

fprintf('============================================================\n');
fprintf('  SIMULARE MODULATIE ADAPTIVA\n');
fprintf('============================================================\n');
fprintf('  Numar blocuri:       %d\n', num_blocuri);
fprintf('  Biti per bloc:       %d\n', biti_per_bloc);
fprintf('  SNR mediu:           %d dB\n', SNR_mediu_dB);
fprintf('  Frecventa Doppler:   %d Hz\n', fd);
fprintf('  Praguri: BPSK<%.0f | QPSK<%.0f | 16QAM<%.0f | 64QAM>=%.0f dB\n', ...
    prag_QPSK, prag_16QAM, prag_64QAM, prag_64QAM);
fprintf('============================================================\n\n');

%% ===================== BUCLA PRINCIPALA DE SIMULARE =====================

for bloc = 1:num_blocuri

    % --- Pasul 1: Obtinerea SNR-ului instantaneu din canalul Rayleigh ---
    % Puterea instantanee a canalului
    putere_canal = abs(h_fading(bloc))^2;
    % SNR instantaneu in dB
    snr_inst_dB = SNR_mediu_dB + 10*log10(putere_canal);
    snr_instantaneu(bloc) = snr_inst_dB;

    % --- Pasul 2: Selectia adaptiva a modulatiei ---
    [mod_sel, bps] = select_modulation(snr_inst_dB, praguri);
    mod_selectata{bloc} = mod_sel;
    biti_per_simbol(bloc) = bps;

    % --- Pasul 3: Generare biti aleatori ---
    biti_tx = randi([0 1], 1, biti_per_bloc);

    % --- Pasul 4: MODULATIE ADAPTIVA ---
    % Ajustam numarul de biti la un multiplu de bps
    num_biti_util = floor(biti_per_bloc / bps) * bps;
    biti_adaptiv = biti_tx(1:num_biti_util);

    % Modulatie
    simboluri_tx = modulate_signal(biti_adaptiv, mod_sel);

    % --- Pasul 5: Transmisie prin canal ---
    % Aplicam fading-ul si zgomotul AWGN
    snr_liniar = 10^(snr_inst_dB / 10);
    putere_semnal = mean(abs(simboluri_tx).^2);
    sigma_zgomot = sqrt(putere_semnal / (2 * snr_liniar));

    zgomot = sigma_zgomot * (randn(size(simboluri_tx)) + 1j * randn(size(simboluri_tx)));
    simboluri_rx = simboluri_tx .* h_fading(bloc) + zgomot;

    % Egalizare ZF (Zero Forcing)
    simboluri_egalizate = simboluri_rx / h_fading(bloc);

    % --- Pasul 6: Demodulatie ---
    biti_rx = demodulate_signal(simboluri_egalizate, mod_sel);

    % --- Pasul 7: Calcul BER si throughput ---
    num_erori = sum(biti_adaptiv ~= biti_rx);
    ber_adaptiv(bloc) = num_erori / num_biti_util;

    % Throughput efectiv = biti/simbol * (1 - BER) [biti/simbol/utilizare canal]
    throughput_adaptiv(bloc) = bps * (1 - ber_adaptiv(bloc));

    % --- Pasul 8: Simulare modulatie FIXA (pentru comparatie) ---
    scheme_fixe = {'BPSK', 'QPSK', '16QAM', '64QAM'};
    bps_fixe = [1, 2, 4, 6];
    ber_fixe_temp = zeros(1, 4);
    tput_fixe_temp = zeros(1, 4);

    for s = 1:4
        bps_f = bps_fixe(s);
        num_biti_f = floor(biti_per_bloc / bps_f) * bps_f;
        biti_f = biti_tx(1:num_biti_f);

        % Modulatie fixa
        sim_tx_f = modulate_signal(biti_f, scheme_fixe{s});

        % Canal (acelasi fading si SNR)
        putere_f = mean(abs(sim_tx_f).^2);
        sigma_f = sqrt(putere_f / (2 * snr_liniar));
        zgomot_f = sigma_f * (randn(size(sim_tx_f)) + 1j * randn(size(sim_tx_f)));
        sim_rx_f = sim_tx_f .* h_fading(bloc) + zgomot_f;
        sim_eq_f = sim_rx_f / h_fading(bloc);

        % Demodulatie fixa
        biti_rx_f = demodulate_signal(sim_eq_f, scheme_fixe{s});

        % BER si throughput
        erori_f = sum(biti_f ~= biti_rx_f);
        ber_fixe_temp(s) = erori_f / num_biti_f;
        tput_fixe_temp(s) = bps_f * (1 - ber_fixe_temp(s));
    end

    ber_fix_bpsk(bloc)   = ber_fixe_temp(1);
    ber_fix_qpsk(bloc)   = ber_fixe_temp(2);
    ber_fix_16qam(bloc)  = ber_fixe_temp(3);
    ber_fix_64qam(bloc)  = ber_fixe_temp(4);
    tput_fix_bpsk(bloc)  = tput_fixe_temp(1);
    tput_fix_qpsk(bloc)  = tput_fixe_temp(2);
    tput_fix_16qam(bloc) = tput_fixe_temp(3);
    tput_fix_64qam(bloc) = tput_fixe_temp(4);

    % Afisare progres
    if mod(bloc, 100) == 0
        fprintf('  Progres: %d/%d blocuri simulate (%.0f%%)\n', ...
            bloc, num_blocuri, 100*bloc/num_blocuri);
    end
end

%% ===================== AFISARE STATISTICI ===============================

fprintf('\n============================================================\n');
fprintf('  REZULTATE SIMULARE\n');
fprintf('============================================================\n');

% Statistici modulatie adaptiva
fprintf('\n--- Modulatie Adaptiva ---\n');
fprintf('  BER mediu:           %.6f\n', mean(ber_adaptiv));
fprintf('  Throughput mediu:    %.3f biti/simbol\n', mean(throughput_adaptiv));

% Procentul utilizarii fiecarei scheme
num_bpsk  = sum(strcmp(mod_selectata, 'BPSK'));
num_qpsk  = sum(strcmp(mod_selectata, 'QPSK'));
num_16qam = sum(strcmp(mod_selectata, '16QAM'));
num_64qam = sum(strcmp(mod_selectata, '64QAM'));
fprintf('  Utilizare BPSK:      %d blocuri (%.1f%%)\n', num_bpsk, 100*num_bpsk/num_blocuri);
fprintf('  Utilizare QPSK:      %d blocuri (%.1f%%)\n', num_qpsk, 100*num_qpsk/num_blocuri);
fprintf('  Utilizare 16-QAM:    %d blocuri (%.1f%%)\n', num_16qam, 100*num_16qam/num_blocuri);
fprintf('  Utilizare 64-QAM:    %d blocuri (%.1f%%)\n', num_64qam, 100*num_64qam/num_blocuri);

% Statistici modulatie fixa
fprintf('\n--- Modulatie Fixa (comparatie) ---\n');
fprintf('  BPSK  - BER mediu: %.6f | Throughput mediu: %.3f biti/simbol\n', ...
    mean(ber_fix_bpsk), mean(tput_fix_bpsk));
fprintf('  QPSK  - BER mediu: %.6f | Throughput mediu: %.3f biti/simbol\n', ...
    mean(ber_fix_qpsk), mean(tput_fix_qpsk));
fprintf('  16QAM - BER mediu: %.6f | Throughput mediu: %.3f biti/simbol\n', ...
    mean(ber_fix_16qam), mean(tput_fix_16qam));
fprintf('  64QAM - BER mediu: %.6f | Throughput mediu: %.3f biti/simbol\n', ...
    mean(ber_fix_64qam), mean(tput_fix_64qam));

fprintf('\n============================================================\n');

%% ===================== GENERARE GRAFICE =================================

% Pregatirea datelor pentru plot
rezultate.timp = timp;
rezultate.snr_instantaneu = snr_instantaneu;
rezultate.praguri = praguri;
rezultate.mod_selectata = mod_selectata;
rezultate.biti_per_simbol = biti_per_simbol;
rezultate.ber_adaptiv = ber_adaptiv;
rezultate.throughput_adaptiv = throughput_adaptiv;
rezultate.ber_fix_bpsk = ber_fix_bpsk;
rezultate.ber_fix_qpsk = ber_fix_qpsk;
rezultate.ber_fix_16qam = ber_fix_16qam;
rezultate.ber_fix_64qam = ber_fix_64qam;
rezultate.tput_fix_bpsk = tput_fix_bpsk;
rezultate.tput_fix_qpsk = tput_fix_qpsk;
rezultate.tput_fix_16qam = tput_fix_16qam;
rezultate.tput_fix_64qam = tput_fix_64qam;

% Apelam functia de plotare
plot_results(rezultate);

% Generam si diagramele de constelatie
plot_constellations(SNR_mediu_dB);

fprintf('\nSimularea s-a finalizat cu succes!\n');
fprintf('Graficele au fost salvate in directorul curent.\n');
