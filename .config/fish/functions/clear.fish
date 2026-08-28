function clear --wraps=clear --description 'Clear screen then show fastfetch'
    builtin echo -ne "\033[H\033[2J\033[3J"
    fastfetch
end
