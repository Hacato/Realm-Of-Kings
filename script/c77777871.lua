--Psybernated Artillery Camilla
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.contact(c,s.fusion,s.fusion,s.fusion)
 p.effect(c,2,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_PZONE,{id,0},CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK,nil,nil,s.cost,s.tg,s.op)
 p.fusion_shared(c,id,0,nil,nil,true)
 local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_CANNOT_BE_EFFECT_TARGET);e:SetValue(aux.tgoval)
 --Continuous attack lock from declaration through the Damage Step.
 local lock=p.effect(c,nil,EFFECT_TYPE_FIELD,EFFECT_CANNOT_ACTIVATE,LOCATION_MZONE,nil,nil,EFFECT_FLAG_PLAYER_TARGET,function(e) return Duel.GetAttacker()==e:GetHandler() end)
 lock:SetTargetRange(0,1);lock:SetValue(aux.TRUE)
 p.effect(c,6,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,1,nil,nil,nil,nil,s.ptg,s.pop)
end
function s.fusion(c) return p.mon(c) and c:IsType(TYPE_FUSION) end
function s.shuffle(c) return p.ban(c) and c:IsAbleToDeck() end
function s.diff(c,e,tp,code) return p.spfilter(c,e,tp) and not c:IsCode(code) end
function s.choices(e,tp,tc)
 local c=e:GetHandler();local code=tc:GetOriginalCode()
 local ct=tc:IsLocation(LOCATION_MZONE) and Duel.GetMZoneCount(tp,tc) or Duel.GetLocationCount(tp,LOCATION_MZONE)
 local a=ct>0 and Duel.IsExistingMatchingCard(s.diff,tp,LOCATION_REMOVED,0,1,nil,e,tp,code)
 local b=Duel.GetMatchingGroupCount(s.shuffle,tp,LOCATION_REMOVED,0,nil)+(tc:IsAbleToDeck() and 1 or 0)>=2
 local d=ct>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
 return a,b,d
end
function s.costfilter(tc,e,tp)
 if not p.handcost(tc) then return false end
 local a,b,c=s.choices(e,tp,tc);return a or b or c
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
 e:SetLabel(tc:GetOriginalCode());Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local code=e:GetLabel();local c=e:GetHandler()
 local a=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.diff,tp,LOCATION_REMOVED,0,1,nil,e,tp,code)
 local b=Duel.IsExistingMatchingCard(s.shuffle,tp,LOCATION_REMOVED,0,2,nil)
 local d=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
 local opts={};local modes={}
 if a then opts[#opts+1]=aux.Stringid(id,3);modes[#modes+1]=1 end
 if b then opts[#opts+1]=aux.Stringid(id,4);modes[#modes+1]=2 end
 if d then opts[#opts+1]=aux.Stringid(id,5);modes[#modes+1]=3 end
 if #opts==0 then e:SetLabel(0);return end
 local m=modes[#opts==1 and 1 or Duel.SelectOption(tp,table.unpack(opts))+1]
 Duel.SetTargetParam(code);e:SetLabel(m)
 if m==1 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
 elseif m==2 then Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_REMOVED)
 else Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0) end
end
function s.op(e,tp)
 local m=e:GetLabel()
 if m==1 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  local code=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,s.diff,tp,LOCATION_REMOVED,0,1,1,nil,e,tp,code)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 elseif m==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,s.shuffle,tp,LOCATION_REMOVED,0,2,2,nil)
  if #g==2 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 elseif m==3 then p.selfop(e,tp) end
end
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
function s.pop(e,tp)
 local c=e:GetHandler();if c:IsRelateToEffect(e) and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
end
