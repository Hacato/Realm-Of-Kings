--Elemental HERO Blaze Neos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcCode2(c,CARD_NEOS,210455903,false,false)
 Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_UPDATE_ATTACK)
 e:SetRange(LOCATION_MZONE)
 e:SetTargetRange(LOCATION_MZONE,0)
 e:SetValue(function(e) local tp=e:GetHandlerPlayer();return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)*400 end)
 c:RegisterEffect(e)
end
s.listed_names={CARD_NEOS,210455903}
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
