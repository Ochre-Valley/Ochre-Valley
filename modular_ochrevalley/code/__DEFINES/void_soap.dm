/// Trait source for everything the void soap applies.
#define VOID_SOAP_TRAIT "void_soap"
/// Can't smell anything. Checked in /mob/living/proc/can_smell().
#define TRAIT_NO_SMELL "no_smell"
/// Body is partly washed away: may scoot along with no arms or legs, but never stands up from it.
#define TRAIT_WASHED_WRIGGLE "washed_wriggle"
/// Crawl speed: seconds per tile = this / SPD, kept between the two limits below. Running doesn't help.
#define VOID_SOAP_CRAWL_FACTOR (4 SECONDS)
#define VOID_SOAP_CRAWL_FASTEST (0.5 SECONDS)
#define VOID_SOAP_CRAWL_SLOWEST (3 SECONDS)
#define MOVESPEED_ID_VOID_SOAP_WRIGGLE "void_soap_wriggle"
