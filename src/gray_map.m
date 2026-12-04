function mapa = gray_map(esquema, M)

    esquema = lower(char(esquema));
    if ~ismember(M, [2 4 8 16])
        error('gray_map:M', 'M = %g no esta contemplado (use 2, 4, 8 o 16).', M);
    end
    k = log2(M);

    LI = M; LQ = 1;
    switch esquema
        case {'ask', 'psk'}
            etiquetas = codigo_gray(k);
        case 'qam'
            [LI, LQ] = dimensiones_qam(M);
            gI = codigo_gray(log2(LI));
            gQ = codigo_gray(log2(LQ));
            etiquetas = zeros(M, k);
            for iQ = 1:LQ
                for iI = 1:LI
                    n = (iQ-1)*LI + iI;
                    etiquetas(n, :) = [gI(iI, :), gQ(iQ, :)];
                end
            end
        otherwise
            error('gray_map:esquema', 'Esquema "%s" desconocido (use ask, psk o qam).', esquema);
    end

    pesos   = 2.^(k-1:-1:0).';
    inversa = zeros(M, 1);
    inversa(etiquetas * pesos + 1) = (1:M).';

    mapa.k         = k;
    mapa.LI        = LI;
    mapa.LQ        = LQ;
    mapa.etiquetas = etiquetas;
    mapa.bits2idx  = @(bits) inversa(reshape(bits, k, []).' * pesos + 1);
    mapa.idx2bits  = @(idx) reshape(etiquetas(idx(:), :).', 1, []);
end

function g = codigo_gray(nbits)
    if nbits == 0
        g = zeros(1, 0);
        return
    end
    n   = (0:2^nbits-1).';
    dec = bitxor(n, bitshift(n, -1));
    g   = zeros(2^nbits, nbits);
    for b = 1:nbits
        g(:, b) = bitget(dec, nbits - b + 1);
    end
end

function [LI, LQ] = dimensiones_qam(M)
    switch M
        case 4,  LI = 2; LQ = 2;
        case 8,  LI = 4; LQ = 2;
        case 16, LI = 4; LQ = 4;
        otherwise
            error('gray_map:M', 'M-QAM con M = %g no esta contemplada.', M);
    end
end
