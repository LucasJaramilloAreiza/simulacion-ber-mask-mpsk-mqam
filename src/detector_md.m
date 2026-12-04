function idx = detector_md(r, S)

    BLOQUE = 65536;
    r = r(:);
    s = S(:).';
    N = numel(r);
    idx = zeros(N, 1);
    for i0 = 1:BLOQUE:N
        i1 = min(i0 + BLOQUE - 1, N);
        d2 = abs(r(i0:i1) - s).^2;
        [~, idx(i0:i1)] = min(d2, [], 2);
    end
end
