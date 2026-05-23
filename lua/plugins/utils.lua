return {
    -- {
    --     "folke/tokyonight.nvim",
    --     config = function() vim.cmd [[colorscheme tokyonight]] end
    -- },
    {
        "olimorris/onedarkpro.nvim",
        priority = 1000,
        config = function()
            vim.cmd("colorscheme onedark")
        end
    },
    {"akinsho/bufferline.nvim", opts = {}},
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        ---@module "ibl"
        ---@type ibl.config
        opts = {}
    }, {"lewis6991/gitsigns.nvim", opts = {}},
    {
        'windwp/nvim-autopairs',
        event = "InsertEnter",
        opts = {}
    }
}

