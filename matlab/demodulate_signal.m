function biti_rx = demodulate_signal(simboluri_rx, tip_modulatie)
%% DEMODULATE_SIGNAL - Demodulatie digitala cu decizie hard
%  ========================================================================
%  Functie care demodulateza simboluri primite (cu zgomot) folosind
%  decizia hard pe baza distantei minime fata de punctele din constelatie.
%
%  Intrari:
%    simboluri_rx   - Vector de simboluri complexe primite (cu zgomot)
%    tip_modulatie  - String: 'BPSK', 'QPSK', '16QAM', '64QAM'
%
%  Iesiri:
%    biti_rx        - Vector de biti demodulati
%
%  Exemplu:
%    biti = demodulate_signal(simboluri_rx, 'QPSK');
%  ========================================================================

    switch upper(tip_modulatie)

        case 'BPSK'
            %% BPSK - Demodulatie (1 bit/simbol)
            % Decizie: Re(simbol) > 0 -> 0, altfel -> 1
            biti_rx = double(real(simboluri_rx) < 0);

        case 'QPSK'
            %% QPSK - Demodulatie (2 biti/simbol)
            num_simboluri = length(simboluri_rx);
            biti_rx = zeros(1, 2 * num_simboluri);

            % Denormalizare
            simboluri_denorm = simboluri_rx * sqrt(2);

            % Componenta I -> bit impar
            % Componenta Q -> bit par
            biti_rx(1:2:end) = double(real(simboluri_denorm) < 0);
            biti_rx(2:2:end) = double(imag(simboluri_denorm) < 0);

        case '16QAM'
            %% 16-QAM - Demodulatie (4 biti/simbol)
            num_simboluri = length(simboluri_rx);
            biti_rx = zeros(1, 4 * num_simboluri);

            % Denormalizare (factor sqrt(10) folosit la modulatie)
            simboluri_denorm = simboluri_rx * sqrt(10);

            I = real(simboluri_denorm);
            Q = imag(simboluri_denorm);

            % Demodulare componenta I -> 2 biti (cu mapare Gray inversa)
            [b0_I, b1_I] = gray_demap_2bit(I);

            % Demodulare componenta Q -> 2 biti (cu mapare Gray inversa)
            [b0_Q, b1_Q] = gray_demap_2bit(Q);

            % Asamblare biti: [I_MSB, I_LSB, Q_MSB, Q_LSB] per simbol
            biti_rx(1:4:end) = b0_I;
            biti_rx(2:4:end) = b1_I;
            biti_rx(3:4:end) = b0_Q;
            biti_rx(4:4:end) = b1_Q;

        case '64QAM'
            %% 64-QAM - Demodulatie (6 biti/simbol)
            num_simboluri = length(simboluri_rx);
            biti_rx = zeros(1, 6 * num_simboluri);

            % Denormalizare (factor sqrt(42) folosit la modulatie)
            simboluri_denorm = simboluri_rx * sqrt(42);

            I = real(simboluri_denorm);
            Q = imag(simboluri_denorm);

            % Demodulare componenta I -> 3 biti (cu mapare Gray inversa)
            [b0_I, b1_I, b2_I] = gray_demap_3bit(I);

            % Demodulare componenta Q -> 3 biti (cu mapare Gray inversa)
            [b0_Q, b1_Q, b2_Q] = gray_demap_3bit(Q);

            % Asamblare biti per simbol
            biti_rx(1:6:end) = b0_I;
            biti_rx(2:6:end) = b1_I;
            biti_rx(3:6:end) = b2_I;
            biti_rx(4:6:end) = b0_Q;
            biti_rx(5:6:end) = b1_Q;
            biti_rx(6:6:end) = b2_Q;

        otherwise
            error('Tip de modulatie necunoscut: %s', tip_modulatie);
    end
end

%% ===================== FUNCTII AUXILIARE =================================

function [b0, b1] = gray_demap_2bit(valori)
%% Demapare Gray inversa pentru 2 biti din nivel amplitudine
%  Maparea originala: 00->+3, 01->+1, 11->-1, 10->-3
%  Decizie pe baza regiunilor:
%    val > 2  -> 00 (+3)
%    0 < val <= 2 -> 01 (+1)
%    -2 < val <= 0 -> 11 (-1)
%    val <= -2 -> 10 (-3)

    % b0 (MSB) - semnul: pozitiv -> 0, negativ -> 1
    b0 = double(valori < 0);

    % b1 (LSB) - amplitudinea: |val| > 2 -> 0 (mare), |val| <= 2 -> 1 (mic)
    b1 = double(abs(valori) < 2);
end

function [b0, b1, b2] = gray_demap_3bit(valori)
%% Demapare Gray inversa pentru 3 biti din nivel amplitudine
%  Maparea originala:
%    000->+7, 001->+5, 011->+3, 010->+1
%    110->-1, 111->-3, 101->-5, 100->-7
%
%  Regiuni de decizie: ...-6...-4...-2...0...+2...+4...+6...
%    val > 6  -> +7 (000)
%    4 < val <= 6 -> +5 (001)
%    2 < val <= 4 -> +3 (011)
%    0 < val <= 2 -> +1 (010)
%    -2 < val <= 0 -> -1 (110)
%    -4 < val <= -2 -> -3 (111)
%    -6 < val <= -4 -> -5 (101)
%    val <= -6 -> -7 (100)

    % b0 (MSB) - semnul
    b0 = double(valori < 0);

    % Lucram cu valori absolute
    abs_val = abs(valori);

    % Determinam nivelul (0,1,2,3 corespunzand amplitudinilor 7,5,3,1)
    % Praguri de decizie: 2, 4, 6
    nivel = zeros(size(valori));
    nivel(abs_val <= 2) = 3;  % amplitudine 1 -> Gray: 10
    nivel(abs_val > 2 & abs_val <= 4) = 2;  % amplitudine 3 -> Gray: 11
    nivel(abs_val > 4 & abs_val <= 6) = 1;  % amplitudine 5 -> Gray: 01
    nivel(abs_val > 6) = 0;  % amplitudine 7 -> Gray: 00

    % Demapare Gray inversa din nivel
    % nivel 0 (7) -> Gray 00 -> b1=0, b2=0
    % nivel 1 (5) -> Gray 01 -> b1=0, b2=1
    % nivel 2 (3) -> Gray 11 -> b1=1, b2=1
    % nivel 3 (1) -> Gray 10 -> b1=1, b2=0

    b1 = double(nivel >= 2);  % b1=1 pentru nivelurile 2,3
    b2 = double(nivel == 1 | nivel == 2);  % b2=1 pentru nivelurile 1,2
end
