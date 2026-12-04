function pb = teoria_pb(esquema, M, EbN0_dB)

    validateattributes(EbN0_dB, {'numeric'}, {'real', 'finite'}, mfilename, 'EbN0_dB');
    esquema = lower(char(esquema));
    if ~ismember(M, [2 4 8 16])
        error('teoria_pb:M', 'M = %g no esta contemplado (use 2, 4, 8 o 16).', M);
    end

    k     = log2(M);
    gamma = 10.^(EbN0_dB / 10);
    Q     = @(x) 0.5 * erfc(x / sqrt(2));

    switch esquema
        case 'ask'
            pb = (2*(M-1) / (M*k)) * Q(sqrt(6*k*gamma / (M^2-1)));

        case 'psk'
            if M <= 4
                pb = Q(sqrt(2*gamma));
            else
                pb = (2/k) * Q(sqrt(2*k*gamma) * sin(pi/M));
            end

        case 'qam'
            switch M
                case 2
                    error('teoria_pb:M', '2-QAM no esta definida; use BPSK (''psk'', 2).');
                case 8
                    pb = (2.5/3) * Q(sqrt(gamma));
                otherwise
                    pb = (4/k) * (1 - 1/sqrt(M)) * Q(sqrt(3*k*gamma / (M-1)));
            end

        otherwise
            error('teoria_pb:esquema', 'Esquema "%s" desconocido (use ask, psk o qam).', esquema);
    end
end
