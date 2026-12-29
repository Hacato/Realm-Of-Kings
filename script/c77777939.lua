--Psybernated Support Joan
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_PSYCHIC),2,2)
 p.effect(c,0,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,CATEGORY_REMOVE,EFFECT_FLAG_DELAY,function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end,nil,s.rtg,s.rop)
 local e=p.effect(c,1,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EFFECT_DESTROY_REPLACE,LOCATION_MZONE,1,nil,nil,nil,nil,s.reptg,s.repop)
 e:SetValue(s.repval)
 p.effect(c,2,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,0},CATEGORY_SPECIAL_SUMMON,nil,nil,p.excost,p.twotg,p.sptwo_op)
end
function s.rmf(c) return (c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup())) and c:IsAbleToRemove() end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=e:GetHandler():GetMaterial():Filter(s.rmf,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
function s.rop(e,tp)
 local g=e:GetHandler():GetMaterial():Filter(s.rmf,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end
function s.repfilter(c,lc)
 return c:IsLocation(LOCATION_MZONE) and c:IsReason(REASON_BATTLE|REASON_EFFECT) and lc:GetLinkedGroup():IsContains(c) and not c:IsReason(REASON_REPLACE)
end
function s.deckfilter(c) return c:IsRace(RACE_PSYCHIC) and c:IsAbleToRemove() end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return eg:IsExists(s.repfilter,1,nil,c) and Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_DECK,0,1,nil) end
 if not Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,1)) then return false end
 local g=eg:Filter(s.repfilter,nil,c)
 if #g>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE);g=g:Select(tp,1,1,nil) end
 e:SetLabelObject(g:GetFirst());return true
end
function s.repval(e,c) return c==e:GetLabelObject() end
function s.repop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_REPLACE) end
end
