function simboluri = modulate_signal(biti, tip_modulatie)
%% MODULATE_SIGNAL - Modulatie digitala cu mapare Gray
%  ========================================================================
%  Functie care moduleaza un sir de biti folosind schema de modulatie
%  specificata. Se foloseste mapare Gray pentru minimizarea erorilor.
%
%  Intrari:
%    biti           - Vector de biti (0 si 1)
%    tip_modulatie  - String: 'BPSK', 'QPSK', '16QAM', '64QAM'
%
%  Iesiri:
%    simboluri      - Vector de simboluri complexe modulate
%
%  Exemplu:
%    simboluri = modulate_signal([0 1 1 0], 'QPSK');
%  ========================================================================

    switch upper(tip_modulatie)

        case 'BPSK'
            %% BPSK - Binary Phase Shift Keying (1 bit/simbol)
            % Mapare: 0 -> +1, 1 -> -1
            simboluri = 1 - 2 * biti;

        case 'QPSK'
            %% QPSK - Quadrature Phase Shift Keying (2 biti/simbol)
            % Mapare Gray pe 2 biti
            % 00 -> +1+j, 01 -> -1+j, 11 -> -1-j, 10 -> +1-j

            % Asiguram ca numarul de biti este par
            num_biti = length(biti);
            num_simboluri = floor(num_biti / 2);
            biti = biti(1:num_simboluri*2);

            % Reorganizam in perechi de 2 biti
            biti_I = biti(1:2:end);  % Bitii impari -> componenta I
            biti_Q = biti(2:2:end);  % Bitii pari  -> componenta Q

            % Mapare Gray: 0 -> +1/sqrt(2), 1 -> -1/sqrt(2)
            I = (1 - 2*biti_I) / sqrt(2);
            Q = (1 - 2*biti_Q) / sqrt(2);

            simboluri = I + 1j*Q;

        case '16QAM'
            %% 16-QAM - 16 Quadrature Amplitude Modulation (4 biti/simbol)
            % Mapare Gray pe 4 biti

            num_biti = length(biti);
            num_simboluri = floor(num_biti / 4);
            biti = biti(1:num_simboluri*4);

            % Reorganizam in grupuri de 4 biti
            biti_reshape = reshape(biti, 4, num_simboluri)';

            % Primii 2 biti -> componenta I (cu mapare Gray)
            % Ultimii 2 biti -> componenta Q (cu mapare Gray)
            I_bits = biti_reshape(:, 1:2);
            Q_bits = biti_reshape(:, 3:4);

            % Mapare Gray 2 biti -> nivel amplitudine
            % 00 -> +3, 01 -> +1, 11 -> -1, 10 -> -3
            I = gray_map_2bit(I_bits);
            Q = gray_map_2bit(Q_bits);

            % Normalizare putere medie la 1
            factor_norm = sqrt(10);  % sqrt(mean(|s|^2)) pentru 16-QAM
            simboluri = (I + 1j*Q) / factor_norm;
            simboluri = simboluri.';

        case '64QAM'
            %% 64-QAM - 64 Quadrature Amplitude Modulation (6 biti/simbol)
            % Mapare Gray pe 6 biti

            num_biti = length(biti);
            num_simboluri = floor(num_biti / 6);
            biti = biti(1:num_simboluri*6);

            % Reorganizam in grupuri de 6 biti
            biti_reshape = reshape(biti, 6, num_simboluri)';

            % Primii 3 biti -> componenta I (cu mapare Gray)
            % Ultimii 3 biti -> componenta Q (cu mapare Gray)
            I_bits = biti_reshape(:, 1:3);
            Q_bits = biti_reshape(:, 4:6);

            % Mapare Gray 3 biti -> nivel amplitudine
            % 000->+7, 001->+5, 011->+3, 010->+1
            % 110->-1, 111->-3, 101->-5, 100->-7
            I = gray_map_3bit(I_bits);
            Q = gray_map_3bit(Q_bits);

            % Normalizare putere medie la 1
            factor_norm = sqrt(42);  % sqrt(mean(|s|^2)) pentru 64-QAM
            simboluri = (I + 1j*Q) / factor_norm;
            simboluri = simboluri.';

        otherwise
            error('Tip de modulatie necunoscut: %s', tip_modulatie);
    end
end

%% ===================== FUNCTII AUXILIARE =================================

function nivel = gray_map_2bit(bits)
%% Mapare Gray pentru 2 biti -> nivel amplitudine
%  00 -> +3, 01 -> +1, 11 -> -1, 10 -> -3

    % Convertim binaer la zecimal cu Gray
    b0 = bits(:, 1);  % MSB
    b1 = bits(:, 2);  % LSB

    % Mapare Gray: b0 determina semnul, b1 determina amplitudinea
    % b0=0 -> pozitiv, b0=1 -> negativ
    % b1=0 -> amplitudine mare (3), b1=1 -> amplitudine mica (1)
    semn = 1 - 2*b0;         % 0->+1, 1->-1
    amplitudine = 2*(1-b1) + 1;  % 0->3, 1->1

    nivel = semn .* amplitudine;
end

function nivel = gray_map_3bit(bits)
%% Mapare Gray pentru 3 biti -> nivel amplitudine
%  000->+7, 001->+5, 011->+3, 010->+1
%  110->-1, 111->-3, 101->-5, 100->-7

    b0 = bits(:, 1);  % MSB - determina semnul
    b1 = bits(:, 2);  % Bit mediu
    b2 = bits(:, 3);  % LSB

    % b0 determina semnul
    semn = 1 - 2*b0;

    % b1, b2 determina amplitudinea cu mapare Gray
    % 00->7, 01->5, 11->3, 10->1
    % Decodare Gray: g1=b1, g0=b1 XOR b2
    gray_val = b1*2 + bitxor(b1, b2);
    amplitudine = 7 - 2*gray_val;

    nivel = semn .* amplitudine;
end
