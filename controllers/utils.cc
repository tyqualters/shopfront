#include "api.h" 
#include <openssl/evp.h>
#include <sodium.h>


// --------------------------------------------------------------
// 
// 	UTILITY FUNCTIONS
// 
// --------------------------------------------------------------

std::string ConvertArgon2(std::string_view message) {
  if (sodium_init() < 0) {
      throw std::runtime_error("Failed to initialize libsodium");
  }

  char hashed[crypto_pwhash_STRBYTES];

  if (crypto_pwhash_str(
          hashed,
          message.data(),
          message.size(),
          crypto_pwhash_OPSLIMIT_MODERATE,
          crypto_pwhash_MEMLIMIT_MODERATE) != 0) {
      throw std::runtime_error("Failed to hash password with Argon2");
  }

  std::string result(hashed);
  sodium_memzero(hashed, sizeof hashed);

  return result;
}

bool VerifyArgon2(std::string_view stored_hash, std::string_view password) {
    if (sodium_init() < 0) {
        throw std::runtime_error("Failed to initialize libsodium");
    }

    /* stored_hash must be NUL-terminated for crypto_pwhash_str_verify() */
    int rc = crypto_pwhash_str_verify(
        stored_hash.data(),
        password.data(),
        password.size()
    );

    return rc == 0;
}

std::string ConvertSha256(std::string message)
{
	// https://docs.openssl.org/3.2/man3/SHA256_Init/#synopsis
	// Changes from legacy code
	// Use EVP_DigestInit_ex, EVP_DigestUpdate, and EVP_DigestFinal_ex
	
	static const char* hexCodes = "0123456789ABCDEF";

	EVP_MD_CTX *mdctx = EVP_MD_CTX_new();
	const EVP_MD *md = EVP_sha256();

	unsigned char md_value[EVP_MAX_MD_SIZE];
	unsigned int md_len;

	if (!EVP_DigestInit_ex(mdctx, md, nullptr))
	{
		LOG_ERROR << "Error: OpenSSL message digest initialization failed";
		EVP_MD_CTX_free(mdctx);
		return std::string();
	}

	if (!EVP_DigestUpdate(mdctx, message.c_str(), message.size()))
	{
		LOG_ERROR << "Error: OpenSSL message digest update failed";
		EVP_MD_CTX_free(mdctx);
		return std::string();
	}

	if (!EVP_DigestFinal_ex(mdctx, md_value, &md_len))
	{
		LOG_ERROR << "Error: OpenSSL message digest finalization failed";
		EVP_MD_CTX_free(mdctx);
		return std::string();
	}

	EVP_MD_CTX_free(mdctx);

	std::string hash;
	hash.reserve((md_len * 2) + 1);

	for(int i = 0; i < md_len; ++i)
	{
		unsigned char byte = md_value[i]; 

		char bytes[2];
		bytes[0] = hexCodes[byte / 16];
		bytes[1] = hexCodes[byte % 16];

		hash += bytes[0]; 
		hash += bytes[1];
	}
	
	return hash;
}

