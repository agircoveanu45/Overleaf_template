function plot_results(rezultate)
%% PLOT_RESULTS - Genereaza graficele rezultatelor simularii
%  ========================================================================
%  Functie care genereaza cele 6 grafice principale ale simularii de
%  modulatie adaptiva. Graficele sunt profesionale, cu etichete, legende
%  si grid. Fiecare grafic este salvat ca .fig si .png.
%
%  Intrari:
%    rezultate - Structura cu campurile:
%      .timp, .snr_instantaneu, .praguri, .mod_selectata, .biti_per_simbol,
%      .ber_adaptiv, .throughput_adaptiv,
%      .ber_fix_bpsk, .ber_fix_qpsk, .ber_fix_16qam, .ber_fix_64qam,
%      .tput_fix_bpsk, .tput_fix_qpsk, .tput_fix_16qam, .tput_fix_64qam
%  ========================================================================

    % Extragem datele din structura
    timp = rezultate.timp;
    snr = rezultate.snr_instantaneu;
    praguri = rezultate.praguri;
    mod_sel = rezultate.mod_selectata;
    bps = rezultate.biti_per_simbol;
    ber_ad = rezultate.ber_adaptiv;
    tput_ad = rezultate.throughput_adaptiv;

    % Directorul pentru salvarea figurilor
    dir_salvare = fileparts(mfilename('fullpath'));
    if isempty(dir_salvare)
        dir_salvare = pwd;
    end

    % Culori profesionale
    culoare_bpsk  = [0.0, 0.45, 0.74];   % Albastru
    culoare_qpsk  = [0.85, 0.33, 0.10];   % Portocaliu
    culoare_16qam = [0.47, 0.67, 0.19];   % Verde
    culoare_64qam = [0.64, 0.08, 0.18];   % Rosu inchis
    culoare_adapt = [0.30, 0.75, 0.93];   % Albastru deschis

    %% ===== GRAFICUL 1: SNR vs Timp cu pragurile de comutare ==============
    fig1 = figure('Name', 'SNR Instantaneu vs Timp', ...
        'Position', [50 400 900 500], 'Color', 'w');

    plot(timp, snr, 'b-', 'LineWidth', 1.2);
    hold on;

    % Liniile pragurilor
    yline(praguri(1), '--', 'Prag QPSK (7 dB)', ...
        'Color', culoare_qpsk, 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
    yline(praguri(2), '--', 'Prag 16-QAM (14 dB)', ...
        'Color', culoare_16qam, 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
    yline(praguri(3), '--', 'Prag 64-QAM (20 dB)', ...
        'Color', culoare_64qam, 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');

    % Coloram zonele de fundal
    ylimite = ylim;
    % Zona BPSK
    fill([timp(1) timp(end) timp(end) timp(1)], ...
        [ylimite(1) ylimite(1) praguri(1) praguri(1)], ...
        culoare_bpsk, 'FaceAlpha', 0.05, 'EdgeColor', 'none');
    % Zona QPSK
    fill([timp(1) timp(end) timp(end) timp(1)], ...
        [praguri(1) praguri(1) praguri(2) praguri(2)], ...
        culoare_qpsk, 'FaceAlpha', 0.05, 'EdgeColor', 'none');
    % Zona 16-QAM
    fill([timp(1) timp(end) timp(end) timp(1)], ...
        [praguri(2) praguri(2) praguri(3) praguri(3)], ...
        culoare_16qam, 'FaceAlpha', 0.05, 'EdgeColor', 'none');
    % Zona 64-QAM
    fill([timp(1) timp(end) timp(end) timp(1)], ...
        [praguri(3) praguri(3) ylimite(2) ylimite(2)], ...
        culoare_64qam, 'FaceAlpha', 0.05, 'EdgeColor', 'none');

    hold off;
    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('SNR Instantaneu [dB]', 'FontSize', 12);
    title('SNR Instantaneu al Canalului cu Pragurile de Comutare', 'FontSize', 14);
    legend('SNR instantaneu', 'Location', 'best');
    grid on;
    set(gca, 'FontSize', 11);

    % Salvare
    savefig(fig1, fullfile(dir_salvare, 'fig1_snr_vs_timp.fig'));
    print(fig1, fullfile(dir_salvare, 'fig1_snr_vs_timp'), '-dpng', '-r300');

    %% ===== GRAFICUL 2: Schema de modulatie selectata vs Timp =============
    fig2 = figure('Name', 'Schema de Modulatie Selectata', ...
        'Position', [100 350 900 500], 'Color', 'w');

    % Convertim tipul modulatiei in valoare numerica pentru plotare
    mod_numeric = bps;

    % Coloram fiecare punct in functie de schema selectata
    idx_bpsk  = (bps == 1);
    idx_qpsk  = (bps == 2);
    idx_16qam = (bps == 4);
    idx_64qam = (bps == 6);

    hold on;
    stem(timp(idx_bpsk), mod_numeric(idx_bpsk), '.', ...
        'Color', culoare_bpsk, 'MarkerSize', 8, 'LineWidth', 0.5);
    stem(timp(idx_qpsk), mod_numeric(idx_qpsk), '.', ...
        'Color', culoare_qpsk, 'MarkerSize', 8, 'LineWidth', 0.5);
    stem(timp(idx_16qam), mod_numeric(idx_16qam), '.', ...
        'Color', culoare_16qam, 'MarkerSize', 8, 'LineWidth', 0.5);
    stem(timp(idx_64qam), mod_numeric(idx_64qam), '.', ...
        'Color', culoare_64qam, 'MarkerSize', 8, 'LineWidth', 0.5);
    hold off;

    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('Biti per Simbol', 'FontSize', 12);
    title('Schema de Modulatie Selectata in Timp', 'FontSize', 14);
    legend('BPSK (1 b/s)', 'QPSK (2 b/s)', '16-QAM (4 b/s)', '64-QAM (6 b/s)', ...
        'Location', 'best');
    yticks([1 2 4 6]);
    yticklabels({'BPSK (1)', 'QPSK (2)', '16-QAM (4)', '64-QAM (6)'});
    ylim([0 7]);
    grid on;
    set(gca, 'FontSize', 11);

    savefig(fig2, fullfile(dir_salvare, 'fig2_modulatie_vs_timp.fig'));
    print(fig2, fullfile(dir_salvare, 'fig2_modulatie_vs_timp'), '-dpng', '-r300');

    %% ===== GRAFICUL 3: BER vs Timp =======================================
    fig3 = figure('Name', 'BER vs Timp', ...
        'Position', [150 300 900 500], 'Color', 'w');

    % Inlocuim BER=0 cu o valoare mica pentru vizualizare pe scala log
    ber_plot = ber_ad;
    ber_plot(ber_plot == 0) = 1e-7;

    semilogy(timp, ber_plot, 'b-', 'LineWidth', 1.2);
    hold on;

    % Linia tinta BER
    yline(1e-3, 'r--', 'Tinta BER = 10^{-3}', ...
        'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');

    hold off;
    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('BER', 'FontSize', 12);
    title('Rata de Eroare pe Bit (BER) - Modulatie Adaptiva', 'FontSize', 14);
    legend('BER adaptiv', 'Tinta BER', 'Location', 'best');
    grid on;
    set(gca, 'FontSize', 11);

    savefig(fig3, fullfile(dir_salvare, 'fig3_ber_vs_timp.fig'));
    print(fig3, fullfile(dir_salvare, 'fig3_ber_vs_timp'), '-dpng', '-r300');

    %% ===== GRAFICUL 4: Throughput Efectiv vs Timp ========================
    fig4 = figure('Name', 'Throughput vs Timp', ...
        'Position', [200 250 900 500], 'Color', 'w');

    plot(timp, tput_ad, 'b-', 'LineWidth', 1.2);
    hold on;

    % Media mobila pentru tendinta
    if length(tput_ad) >= 20
        fereastra = 20;
        medie_mobila = movmean(tput_ad, fereastra);
        plot(timp, medie_mobila, 'r-', 'LineWidth', 2);
        legend('Throughput instantaneu', ...
            sprintf('Media mobila (fereastra=%d)', fereastra), ...
            'Location', 'best');
    else
        legend('Throughput instantaneu', 'Location', 'best');
    end

    hold off;
    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('Throughput Efectiv [biti/simbol]', 'FontSize', 12);
    title('Throughput-ul Efectiv al Modulatiei Adaptive', 'FontSize', 14);
    grid on;
    ylim([0 7]);
    set(gca, 'FontSize', 11);

    savefig(fig4, fullfile(dir_salvare, 'fig4_throughput_vs_timp.fig'));
    print(fig4, fullfile(dir_salvare, 'fig4_throughput_vs_timp'), '-dpng', '-r300');

    %% ===== GRAFICUL 5: BER Comparativ - Fix vs Adaptiv ===================
    fig5 = figure('Name', 'BER Comparativ', ...
        'Position', [250 200 900 500], 'Color', 'w');

    % Calculam BER-ul mediu cumulativ pentru vizualizare mai clara
    ber_cum_adapt = cumsum(ber_ad) ./ (1:length(ber_ad));
    ber_cum_bpsk  = cumsum(rezultate.ber_fix_bpsk) ./ (1:length(rezultate.ber_fix_bpsk));
    ber_cum_qpsk  = cumsum(rezultate.ber_fix_qpsk) ./ (1:length(rezultate.ber_fix_qpsk));
    ber_cum_16qam = cumsum(rezultate.ber_fix_16qam) ./ (1:length(rezultate.ber_fix_16qam));
    ber_cum_64qam = cumsum(rezultate.ber_fix_64qam) ./ (1:length(rezultate.ber_fix_64qam));

    % Inlocuim 0 cu valoare mica
    ber_cum_adapt(ber_cum_adapt == 0) = 1e-7;
    ber_cum_bpsk(ber_cum_bpsk == 0) = 1e-7;
    ber_cum_qpsk(ber_cum_qpsk == 0) = 1e-7;
    ber_cum_16qam(ber_cum_16qam == 0) = 1e-7;
    ber_cum_64qam(ber_cum_64qam == 0) = 1e-7;

    semilogy(timp, ber_cum_bpsk, '-', 'Color', culoare_bpsk, 'LineWidth', 1.5);
    hold on;
    semilogy(timp, ber_cum_qpsk, '-', 'Color', culoare_qpsk, 'LineWidth', 1.5);
    semilogy(timp, ber_cum_16qam, '-', 'Color', culoare_16qam, 'LineWidth', 1.5);
    semilogy(timp, ber_cum_64qam, '-', 'Color', culoare_64qam, 'LineWidth', 1.5);
    semilogy(timp, ber_cum_adapt, 'k-', 'LineWidth', 2.5);
    hold off;

    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('BER Mediu Cumulativ', 'FontSize', 12);
    title('Comparatie BER: Modulatie Fixa vs Adaptiva', 'FontSize', 14);
    legend('BPSK fix', 'QPSK fix', '16-QAM fix', '64-QAM fix', ...
        'ADAPTIV', 'Location', 'best');
    grid on;
    set(gca, 'FontSize', 11);

    savefig(fig5, fullfile(dir_salvare, 'fig5_ber_comparativ.fig'));
    print(fig5, fullfile(dir_salvare, 'fig5_ber_comparativ'), '-dpng', '-r300');

    %% ===== GRAFICUL 6: Throughput Comparativ - Fix vs Adaptiv ============
    fig6 = figure('Name', 'Throughput Comparativ', ...
        'Position', [300 150 900 500], 'Color', 'w');

    % Calculam throughput-ul mediu cumulativ
    tput_cum_adapt = cumsum(tput_ad) ./ (1:length(tput_ad));
    tput_cum_bpsk  = cumsum(rezultate.tput_fix_bpsk) ./ (1:length(rezultate.tput_fix_bpsk));
    tput_cum_qpsk  = cumsum(rezultate.tput_fix_qpsk) ./ (1:length(rezultate.tput_fix_qpsk));
    tput_cum_16qam = cumsum(rezultate.tput_fix_16qam) ./ (1:length(rezultate.tput_fix_16qam));
    tput_cum_64qam = cumsum(rezultate.tput_fix_64qam) ./ (1:length(rezultate.tput_fix_64qam));

    plot(timp, tput_cum_bpsk, '-', 'Color', culoare_bpsk, 'LineWidth', 1.5);
    hold on;
    plot(timp, tput_cum_qpsk, '-', 'Color', culoare_qpsk, 'LineWidth', 1.5);
    plot(timp, tput_cum_16qam, '-', 'Color', culoare_16qam, 'LineWidth', 1.5);
    plot(timp, tput_cum_64qam, '-', 'Color', culoare_64qam, 'LineWidth', 1.5);
    plot(timp, tput_cum_adapt, 'k-', 'LineWidth', 2.5);
    hold off;

    xlabel('Index Bloc', 'FontSize', 12);
    ylabel('Throughput Mediu Cumulativ [biti/simbol]', 'FontSize', 12);
    title('Comparatie Throughput: Modulatie Fixa vs Adaptiva', 'FontSize', 14);
    legend('BPSK fix', 'QPSK fix', '16-QAM fix', '64-QAM fix', ...
        'ADAPTIV', 'Location', 'best');
    grid on;
    ylim([0 7]);
    set(gca, 'FontSize', 11);

    savefig(fig6, fullfile(dir_salvare, 'fig6_throughput_comparativ.fig'));
    print(fig6, fullfile(dir_salvare, 'fig6_throughput_comparativ'), '-dpng', '-r300');

    %% Afisare confirmare
    fprintf('\n--- Grafice generate si salvate ---\n');
    fprintf('  fig1_snr_vs_timp.png\n');
    fprintf('  fig2_modulatie_vs_timp.png\n');
    fprintf('  fig3_ber_vs_timp.png\n');
    fprintf('  fig4_throughput_vs_timp.png\n');
    fprintf('  fig5_ber_comparativ.png\n');
    fprintf('  fig6_throughput_comparativ.png\n');

end
