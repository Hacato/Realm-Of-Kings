--Elemental HERO Black Neos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcCode2(c,CARD_NEOS,210455906,false,false)
 Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_DISABLE)
 e:SetRange(LOCATION_MZONE)
 e:SetTargetRange(0,LOCATION_MZONE)
 c:RegisterEffect(e)
end
s.listed_names={CARD_NEOS,210455906}
s.material_setcode={SET_HERO,SET_ELEMENTAL_HERO,SET_NEOS,SET_NEO_SPACIAN}
function s.contactfil(tp)
 return Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_ONFIELD,0,nil)
end
function s.contactop(g,tp)
 Duel.ConfirmCards(1-tp,g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL)
end
function s.splimit(e,se,sp,st)
 return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end
