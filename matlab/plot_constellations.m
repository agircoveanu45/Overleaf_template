function plot_constellations(SNR_dB)
%% PLOT_CONSTELLATIONS - Genereaza diagramele de constelatie
%  ========================================================================
%  Creeaza un subplot 2x4 cu diagramele de constelatie pentru toate cele
%  4 scheme de modulatie (BPSK, QPSK, 16-QAM, 64-QAM), atat fara zgomot
%  (randul de sus) cat si cu zgomot AWGN (randul de jos).
%
%  Intrari:
%    SNR_dB - SNR-ul pentru simularea zgomotului [dB] (default: 15)
%
%  Iesiri:
%    Figura salvata ca .fig si .png
%
%  Exemplu:
%    plot_constellations(15);
%  ========================================================================

    if nargin < 1
        SNR_dB = 15;  % SNR implicit
    end

    % Directorul pentru salvare
    dir_salvare = fileparts(mfilename('fullpath'));
    if isempty(dir_salvare)
        dir_salvare = pwd;
    end

    % Parametri
    num_simboluri = 2000;  % Numarul de simboluri pentru vizualizarea cu zgomot
    scheme = {'BPSK', 'QPSK', '16QAM', '64QAM'};
    bps_val = [1, 2, 4, 6];
    titluri = {'BPSK (1 bit/simbol)', 'QPSK (2 biti/simbol)', ...
               '16-QAM (4 biti/simbol)', '64-QAM (6 biti/simbol)'};

    % Culori
    culoare_clean = [0.0, 0.45, 0.74];    % Albastru
    culoare_noisy = [0.85, 0.33, 0.10];   % Portocaliu
    culoare_ideal = [0.0, 0.45, 0.74];    % Albastru

    % SNR liniar
    snr_lin = 10^(SNR_dB / 10);

    %% Crearea figurii
    fig = figure('Name', 'Diagrame de Constelatie', ...
        'Position', [50 50 1400 700], 'Color', 'w');

    for s = 1:4
        %% ------ Randul 1: Constelatie FARA zgomot (ideala) ------
        subplot(2, 4, s);

        % Generam toate simbolurile posibile
        M = 2^bps_val(s);  % Ordinul modulatiei
        num_biti_ideal = bps_val(s) * M;

        % Generam toti vectorii de biti posibili
        if M <= 64
            % Generam toate combinatiile de biti
            all_bits = zeros(M, bps_val(s));
            for k = 0:(M-1)
                for b = 1:bps_val(s)
                    all_bits(k+1, b) = bitand(bitshift(k, -(bps_val(s)-b)), 1);
                end
            end
            biti_ideali = reshape(all_bits', 1, []);
        else
            biti_ideali = randi([0 1], 1, num_biti_ideal);
        end

        % Modulatie
        sim_ideale = modulate_signal(biti_ideali, scheme{s});

        % Plotare
        plot(real(sim_ideale), imag(sim_ideale), 'o', ...
            'Color', culoare_clean, 'MarkerFaceColor', culoare_clean, ...
            'MarkerSize', 8, 'LineWidth', 1.5);

        % Adaugam etichete binare pentru constelatii mici
        if M <= 16
            hold on;
            puncte_unice = unique([real(sim_ideale)', imag(sim_ideale)'], 'rows');
            for p = 1:size(puncte_unice, 1)
                % Gasim bitii corespunzatori
                idx = find(abs(real(sim_ideale) - puncte_unice(p,1)) < 1e-6 & ...
                           abs(imag(sim_ideale) - puncte_unice(p,2)) < 1e-6, 1);
                if ~isempty(idx)
                    bit_start = (idx-1)*bps_val(s) + 1;
                    bit_end = idx*bps_val(s);
                    if bit_end <= length(biti_ideali)
                        eticheta = num2str(biti_ideali(bit_start:bit_end));
                        eticheta = strrep(eticheta, ' ', '');
                        text(puncte_unice(p,1)+0.05, puncte_unice(p,2)+0.1, ...
                            eticheta, 'FontSize', 7, 'Color', [0.3 0.3 0.3]);
                    end
                end
            end
            hold off;
        end

        grid on;
        axis equal;
        xlabel('I (In-phase)', 'FontSize', 10);
        ylabel('Q (Quadrature)', 'FontSize', 10);
        title(sprintf('%s - Ideala', titluri{s}), 'FontSize', 11);

        % Setam axele simetrice
        max_val = max(max(abs(real(sim_ideale))), max(abs(imag(sim_ideale)))) * 1.3;
        if max_val > 0
            xlim([-max_val max_val]);
            ylim([-max_val max_val]);
        end

        % Adaugam axele de referinta
        hold on;
        xline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.3);
        yline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.3);
        hold off;

        %% ------ Randul 2: Constelatie CU zgomot (AWGN) ------
        subplot(2, 4, s + 4);

        % Generam mai multe simboluri pentru vizualizare cu zgomot
        biti_zgomot = randi([0 1], 1, num_simboluri * bps_val(s));
        sim_tx = modulate_signal(biti_zgomot, scheme{s});

        % Adaugam zgomot AWGN
        putere_semnal = mean(abs(sim_tx).^2);
        sigma = sqrt(putere_semnal / (2 * snr_lin));
        zgomot = sigma * (randn(size(sim_tx)) + 1j * randn(size(sim_tx)));
        sim_rx = sim_tx + zgomot;

        % Plotare simboluri cu zgomot
        plot(real(sim_rx), imag(sim_rx), '.', ...
            'Color', [culoare_noisy, 0.3], 'MarkerSize', 4);
        hold on;

        % Suprapunem punctele ideale
        sim_ideale2 = modulate_signal(biti_ideali, scheme{s});
        plot(real(sim_ideale2), imag(sim_ideale2), 'o', ...
            'Color', culoare_ideal, 'MarkerFaceColor', 'w', ...
            'MarkerSize', 6, 'LineWidth', 2);

        % Axe de referinta
        xline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.3);
        yline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.3);
        hold off;

        grid on;
        axis equal;
        xlabel('I (In-phase)', 'FontSize', 10);
        ylabel('Q (Quadrature)', 'FontSize', 10);
        title(sprintf('%s - Cu zgomot (SNR=%d dB)', titluri{s}, SNR_dB), 'FontSize', 11);

        % Axele putin mai largi pentru a vedea dispersia
        max_val_noisy = max(max(abs(real(sim_rx))), max(abs(imag(sim_rx)))) * 1.1;
        if max_val_noisy > 0
            xlim([-max_val_noisy max_val_noisy]);
            ylim([-max_val_noisy max_val_noisy]);
        end
    end

    % Titlu general
    sgtitle(sprintf('Diagrame de Constelatie - Comparatie Ideala vs Cu Zgomot (SNR = %d dB)', ...
        SNR_dB), 'FontSize', 14, 'FontWeight', 'bold');

    % Salvare
    savefig(fig, fullfile(dir_salvare, 'fig7_constelatii.fig'));
    print(fig, fullfile(dir_salvare, 'fig7_constelatii'), '-dpng', '-r300');

    fprintf('  fig7_constelatii.png\n');

end
