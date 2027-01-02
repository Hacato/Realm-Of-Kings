--Maid From Candy — staged, creator source SWJT029
local s,id=GetID()
local SUGAR,SPICE,CANDY=800000380,800000381,800000382
s.listed_names={SUGAR,SPICE,CANDY}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.matfilter(c,code)
 return c:IsCode(code) and c:IsMonster() and c:IsAbleToRemove()
end
function s.candyfilter(c,e,tp,g)
 return c:IsCode(CANDY) and c:IsType(TYPE_FUSION) and not g:IsExists(function(mc,fc,p) return not mc:IsCanBeFusionMaterial(fc,MATERIAL_FUSION,p) end,1,nil,c,tp) and Duel.GetLocationCountFromEx(tp,tp,g,c)>0
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.pairfilter(c,e,tp,g)
 local sg=Group.FromCards(c)
 sg:Merge(g)
 return Duel.IsExistingMatchingCard(s.candyfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,sg)
end
function s.firstfilter(c,e,tp,f)
 return Duel.IsExistingMatchingCard(f,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,c,SPICE)
  and Duel.GetMatchingGroup(f,tp,LOCATION_MZONE|LOCATION_GRAVE,0,c,SPICE):IsExists(s.pairfilter,1,nil,e,tp,Group.FromCards(c))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,e:GetHandler())
  and Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,SUGAR):IsExists(s.firstfilter,1,nil,e,tp,s.matfilter)
 end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,3,tp,LOCATION_MZONE|LOCATION_GRAVE|LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local f=aux.NecroValleyFilter(s.matfilter)
 local hg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_HAND,0,e:GetHandler())
 local g=Duel.GetMatchingGroup(f,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,SUGAR):Filter(s.firstfilter,nil,e,tp,f)
 if #hg==0 or #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local sugar=g:Select(tp,1,1,nil):GetFirst()
 local pg=Group.FromCards(sugar)
 local sg=Duel.GetMatchingGroup(f,tp,LOCATION_MZONE|LOCATION_GRAVE,0,sugar,SPICE):Filter(s.pairfilter,nil,e,tp,pg)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local spice=sg:Select(tp,1,1,nil):GetFirst()
 pg:AddCard(spice)
 local cg=Duel.GetMatchingGroup(s.candyfilter,tp,LOCATION_EXTRA,0,nil,e,tp,pg)
 if #cg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local candy=cg:Select(tp,1,1,nil):GetFirst()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local h=hg:Select(tp,1,1,nil):GetFirst()
 candy:SetMaterial(pg)
 -- Sugar/Spice are Fusion Materials; hand card is an extra banishment requirement, not a material.
 if Duel.Remove(pg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=2
  or #pg:Filter(Card.IsLocation,nil,LOCATION_REMOVED)~=2 then return end
 if Duel.Remove(h,POS_FACEUP,REASON_EFFECT)~=1 or not h:IsLocation(LOCATION_REMOVED) then return end
 if Duel.GetLocationCountFromEx(tp,tp,nil,candy)>0
  and Duel.SpecialSummon(candy,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
  candy:CompleteProcedure()
 end
end
