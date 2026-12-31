AbyssalDread=AbyssalDread or {}
local A=AbyssalDread
A.SET=0xf18; A.RACE=RACE_AQUA|RACE_FISH|RACE_SEASERPENT
function A.sea(tc) return tc:IsRace(A.RACE) end
function A.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function A.lock(e,tp)
 local l=Effect.CreateEffect(e:GetHandler());l:SetType(EFFECT_TYPE_FIELD);l:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);l:SetProperty(EFFECT_FLAG_PLAYER_TARGET);l:SetTargetRange(1,0);l:SetTarget(function(_,tc) return not A.sea(tc) end);l:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(l,tp)
end
function A.disc(tc) return A.sea(tc) and tc:IsDiscardable() and tc:IsAbleToGraveAsCost() end
function A.spf(tc,e,tp,race)
 return tc:IsRace(race) and (not tc:IsLocation(LOCATION_REMOVED) or tc:IsFaceup()) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function A.sp(e,tp,loc,race)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(A.spf),tp,loc,0,1,1,nil,e,tp,race)
 return #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
end
function A.sptg(loc,race)
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(A.spf),tp,loc,0,1,nil,e,tp,race) end;Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc) end
end
function A.search(f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end;Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g);return true end;return false
 end
end
