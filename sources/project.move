module MyModule::BlockchainJournal {
    use aptos_framework::signer;
    use std::string::{Self, String};
    use std::vector;
    use aptos_framework::timestamp;

    /// Struct representing a journal entry
    struct JournalEntry has store, copy {
        content: String,        
        timestamp: u64,         
        entry_id: u64,         
    }

    /// Struct representing a user's journal collection
    struct Journal has store, key {
        entries: vector<JournalEntry>,  
        next_entry_id: u64,             
    }

    /// Function to create a new journal for a user
    public fun create_journal(owner: &signer) {
        let journal = Journal {
            entries: vector::empty<JournalEntry>(),
            next_entry_id: 1,
        };
        move_to(owner, journal);
    }

    /// Function to add a new entry to the user's journal
    public fun add_entry(owner: &signer, content: String) acquires Journal {
        let owner_addr = signer::address_of(owner);
        let journal = borrow_global_mut<Journal>(owner_addr);
        
        let new_entry = JournalEntry {
            content,
            timestamp: timestamp::now_seconds(),
            entry_id: journal.next_entry_id,
        };
        
        vector::push_back(&mut journal.entries, new_entry);
        journal.next_entry_id = journal.next_entry_id + 1;
    }
}