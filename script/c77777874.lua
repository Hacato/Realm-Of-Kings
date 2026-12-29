--Psyberspace
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.effect(c,nil,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 p.effect(c,0,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,1,CATEGORY_REMOVE|CATEGORY_DRAW,nil,nil,nil,s.dtg,s.dop)
 local e=p.effect(c,nil,EFFECT_TYPE_FIELD,EFFECT_INDESTRUCTABLE_COUNT,LOCATION_FZONE)
 e:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE);e:SetTarget(aux.TargetBoolFunction(p.mon));e:SetCountLimit(1);e:SetValue(s.indct)
 p.effect(c,1,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_TO_GRAVE,nil,{id,0},CATEGORY_REMOVE|CATEGORY_TODECK|CATEGORY_DRAW,EFFECT_FLAG_DELAY,nil,nil,s.gtg,s.gop)
end
function s.indct(e,re,r,rp) return (r&(REASON_BATTLE|REASON_EFFECT))~=0 end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingMatchingCard(p.handrm,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND|LOCATION_MZONE);Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.dop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,p.handrm,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil)
 if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
end
function s.shuffle(c) return p.ban(c) and c:IsAbleToDeck() end
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_REMOVED)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.gop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.Remove(c,POS_FACEUP,REASON_EFFECT)==0 then return end
 if not Duel.IsExistingMatchingCard(s.shuffle,tp,LOCATION_REMOVED,0,2,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.shuffle,tp,LOCATION_REMOVED,0,2,2,nil)
 if #g==2 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==2 then Duel.Draw(tp,2,REASON_EFFECT) end
end
