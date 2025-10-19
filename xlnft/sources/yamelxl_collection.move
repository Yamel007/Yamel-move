module xlnft::yamelxl_collection;

use std::string;
use sui::display;
use sui::object;
use sui::package::Publisher;
use sui::transfer;
use sui::tx_context;
use sui::vec_map;

public struct Nft has key, store {
    id: object::UID,
    group_id: string::String,
    type1: u64,
    name: string::String,
    index: u64,
    description: string::String,
    media_url: string::String,
    attributes: vec_map::VecMap<string::String, string::String>,
}

/// Mint an NFT and send it to caller
public entry fun nft_to_sender(
    group_id: vector<u8>,
    type1: u64,
    name: vector<u8>,
    index: u64,
    description: vector<u8>,
    media_url: vector<u8>,
    ctx: &mut tx_context::TxContext,
) {
    let sender_addr = tx_context::sender(ctx);

    let nft = Nft {
        id: object::new(ctx),
        group_id: string::utf8(group_id),
        type1,
        name: string::utf8(name),
        index,
        description: string::utf8(description),
        media_url: string::utf8(media_url),
        attributes: vec_map::empty(),
    };

    transfer::transfer(nft, sender_addr);
}

/// Create a display so wallets/explorers know how to render the NFT
public entry fun create_display(publisher: &Publisher, ctx: &mut tx_context::TxContext) {
    let mut disp = display::new<Nft>(publisher, ctx);

    display::add(&mut disp, string::utf8(b"name"), string::utf8(b"{name}"));
    display::add(&mut disp, string::utf8(b"description"), string::utf8(b"{description}"));
    display::add(&mut disp, string::utf8(b"image_url"), string::utf8(b"{media_url}"));

    display::update_version(&mut disp);
    transfer::public_share_object(disp);
}
